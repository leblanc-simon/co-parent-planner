import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n/locale_controller.dart';
import '../network/api_clients.dart';
import '../session/session_scope.dart';
import '../storage/storage_providers.dart';
import '../sync/outbox_service.dart';
import 'device_registration.dart';
import 'push_gateway.dart';

/// Passerelle push de l'app. Surchargée au démarrage (`main.dart`) par celle
/// que `FirebasePushGateway.initialize` a pu construire ; inerte par défaut,
/// ce qui est aussi l'état des tests.
final pushGatewayProvider = Provider<PushGateway>(
  (ref) => const UnavailablePushGateway(),
);

final deviceRegistrationProvider = Provider<DeviceRegistration>(
  (ref) => DeviceRegistration(
    clients: ref.watch(apiClientsProvider),
    storage: ref.watch(secureStorageProvider),
    outbox: () => ref.read(outboxServiceProvider),
  ),
);

/// État du push sur cet appareil, tel que l'écran de réglages l'affiche.
class PushState {
  const PushState({required this.permission, this.registered = false});

  final PushPermission permission;

  /// L'appareil est enregistré auprès du serveur pour le compte connecté.
  final bool registered;

  PushState copyWith({PushPermission? permission, bool? registered}) =>
      PushState(
        permission: permission ?? this.permission,
        registered: registered ?? this.registered,
      );
}

/// Cycle de vie permission ↔ FID ↔ enregistrement serveur (Lot 11 §3.7).
///
/// - **Jamais d'invite au lancement** : la permission se demande sur un geste
///   de l'utilisateur (activer un push dans les réglages), pas au premier
///   écran — l'invite iOS ne s'affiche qu'une fois dans la vie de l'app.
/// - **Enregistrement à chaque ouverture de session** quand la permission est
///   accordée : idempotent côté serveur, il tient `last_seen_at` à jour (un
///   appareil muet trop longtemps est purgé) et rattrape un FID qui a tourné.
/// - **Permission retirée dans les réglages système** : constatée au retour
///   au premier plan, elle révoque l'appareil côté serveur (US-PUSH-6).
/// - **Déconnexion** : révocation serveur puis désinscription FCM — la
///   seconde suffit si la première n'a pas pu partir.
/// - **FID désinscrit par FCM** (`onUnregistered`) : l'enregistrement serveur
///   qui le portait est révoqué.
class PushController extends Notifier<PushState> {
  StreamSubscription<String>? _registrations;
  StreamSubscription<String>? _unregistrations;

  /// Inscription en cours : le FID qu'elle obtient est aussi annoncé par
  /// `onRegistered`, qui ne doit pas déclencher un second enregistrement.
  bool _registering = false;

  /// Dernier FID présenté au serveur par cette instance.
  String? _presentedFid;

  PushGateway get _gateway => ref.read(pushGatewayProvider);
  DeviceRegistration get _registration => ref.read(deviceRegistrationProvider);

  @override
  PushState build() {
    final gateway = ref.watch(pushGatewayProvider);
    _registrations = gateway.onRegistered.listen(_onRegistered);
    _unregistrations = gateway.onUnregistered.listen(_onUnregistered);
    ref.onDispose(() {
      _registrations?.cancel();
      _unregistrations?.cancel();
    });
    // Session déjà ouverte à la construction : même alignement qu'à la
    // connexion. La session est lue, pas écoutée — les ouvertures suivantes
    // passent par [pushSessionSyncProvider].
    if (ref.read(currentUserIdProvider) != null) {
      unawaited(Future(() => ref.mounted ? refresh() : null));
    }
    return PushState(
      permission: gateway.isAvailable
          ? PushPermission.notDetermined
          : PushPermission.unavailable,
    );
  }

  /// Relit la permission et aligne l'enregistrement serveur sur elle.
  /// Appelée à l'ouverture de session et au retour au premier plan.
  Future<void> refresh() async {
    final permission = await _gateway.permission();
    if (!ref.mounted) return;
    state = state.copyWith(permission: permission);
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    if (permission == PushPermission.granted) {
      await _register(userId);
    } else if (await _registration.current(userId) != null) {
      await _registration.unregister(userId);
      state = state.copyWith(registered: false);
    }
  }

  /// Demande la permission système (geste de l'utilisateur) et, accordée,
  /// enregistre l'appareil. Renvoie l'état obtenu.
  Future<PushPermission> requestPermission() async {
    final permission = await _gateway.requestPermission();
    state = state.copyWith(permission: permission);
    final userId = ref.read(currentUserIdProvider);
    if (permission == PushPermission.granted && userId != null) {
      await _register(userId);
    }
    return state.permission;
  }

  /// Déconnexion volontaire : à appeler **avant** d'effacer la session, tant
  /// que le jeton d'accès permet encore la révocation. Ne lève jamais.
  Future<void> signOut(String userId) async {
    await _registration.unregister(userId);
    await _gateway.unregister();
    _presentedFid = null;
    state = state.copyWith(registered: false);
  }

  /// Session perdue ou compte supprimé : aucune requête authentifiée n'est
  /// plus possible, seule l'installation peut encore être désinscrite de FCM.
  Future<void> forget() async {
    await _gateway.unregister();
    _presentedFid = null;
    state = state.copyWith(registered: false);
  }

  Future<void> _register(String userId) async {
    _registering = true;
    final String? fid;
    try {
      fid = await _gateway.register();
    } finally {
      _registering = false;
    }
    if (!ref.mounted) return;
    if (fid == null) {
      // Permission accordée mais aucune inscription : pas de service push ici.
      state = state.copyWith(permission: PushPermission.unavailable);
      return;
    }
    await _present(userId, fid);
  }

  Future<void> _present(String userId, String fid) async {
    _presentedFid = fid;
    try {
      final device = await _registration.register(
        userId: userId,
        fid: fid,
        locale: ref.read(localeProvider).toLanguageTag(),
      );
      // `null` = mis en file hors-ligne : il sera rejoué au retour du réseau.
      state = state.copyWith(registered: device != null);
    } catch (_) {
      // Refus serveur inattendu : le prochain lancement réessaiera.
    }
  }

  Future<void> _onRegistered(String fid) async {
    if (_registering || fid == _presentedFid) return;
    final userId = ref.read(currentUserIdProvider);
    if (userId == null || state.permission != PushPermission.granted) return;
    await _present(userId, fid);
  }

  Future<void> _onUnregistered(String fid) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    if ((await _registration.current(userId))?.fid != fid) return;
    await _registration.unregister(userId);
    if (fid == _presentedFid) _presentedFid = null;
    if (ref.mounted) state = state.copyWith(registered: false);
  }
}

final pushControllerProvider = NotifierProvider<PushController, PushState>(
  PushController.new,
);

/// Suit la session pour le [PushController] : enregistre l'appareil à chaque
/// ouverture de session. Séparé du contrôleur, que `AuthController` appelle
/// à la déconnexion : si le contrôleur écoutait lui-même la session, les deux
/// dépendraient l'un de l'autre, ce que Riverpod refuse.
///
/// Doit rester **écouté** (`app.dart`) : un provider sans écouteur est mis en
/// pause et ne verrait pas la connexion.
final pushSessionSyncProvider = Provider<void>((ref) {
  // Construit le contrôleur, qui s'aligne seul sur une session déjà ouverte.
  ref.read(pushControllerProvider);
  ref.listen<String?>(currentUserIdProvider, (previous, next) {
    if (next != null && next != previous) {
      unawaited(ref.read(pushControllerProvider.notifier).refresh());
    }
  });
});
