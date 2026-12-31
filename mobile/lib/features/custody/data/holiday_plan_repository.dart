import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../api/generated/exports.dart' as api;
import '../../../core/error/api_exception.dart';
import '../../../core/network/api_clients.dart';
import '../../../core/session/session_scope.dart';
import '../../../core/sync/idempotency_scope.dart';
import '../../../core/sync/outbox_queued_exception.dart';
import '../../../core/sync/outbox_service.dart';
import '../../../core/sync/read_cache.dart';
import '../../family/application/family_context.dart';
import '../application/holiday_plan_spec.dart';

/// Planning d'une période lu avec repli cache : [stale] dit qu'il vient du dernier état connu.
class HolidayPlanView {
  const HolidayPlanView({required this.plan, required this.stale});

  final api.HolidayPlan plan;
  final bool stale;
}

/// Planning des vacances (spec planning-vacances §9) : lecture, aperçu, brouillon, proposition,
/// contraintes. Le scope `X-Family-Id` est posé par l'intercepteur réseau.
///
/// Trois régimes hors ligne, voulus distincts :
/// - **lectures** (planning, fil, contraintes) : repli sur le cache local ;
/// - **brouillon et contraintes** : mis en file dans l'outbox, rejoués au retour réseau ;
/// - **envoi, acceptation, clôture, application** : réseau obligatoire. Une acceptation rejouée
///   des heures plus tard sur une version dépassée n'aurait aucun sens — l'erreur remonte.
class HolidayPlanRepository {
  HolidayPlanRepository(this._clients, this._cache, this._outbox);

  final ApiClients _clients;
  final ReadCache _cache;
  final OutboxService _outbox;

  /// Planning de la période, ou `null` hors ligne sans rien en cache.
  Future<HolidayPlanView?> getPlan(
    String userId,
    String familyId,
    String holidayId,
  ) async {
    final result = await _cache.list<api.HolidayPlan>(
      userId: userId,
      familyId: familyId,
      endpoint: 'holiday-plan:$holidayId',
      networkCall: () async => [
        await _clients.holidayPlans.apiHolidaysIdplanGet(id: holidayId),
      ],
      toJson: (p) => p.toJson(),
      fromJson: api.HolidayPlan.fromJson,
    );
    if (!result.available || result.items.isEmpty) return null;
    return HolidayPlanView(plan: result.items.first, stale: result.stale);
  }

  Future<CachedResult<api.HolidayConstraint>> listConstraints(
    String userId,
    String familyId,
    String holidayId,
  ) => _cache.list<api.HolidayConstraint>(
    userId: userId,
    familyId: familyId,
    endpoint: 'holiday-constraints:$holidayId',
    networkCall: () => _clients.holidayConstraints
        .apiHolidaysIdconstraintsGetCollection(id: holidayId),
    toJson: (c) => c.toJson(),
    fromJson: api.HolidayConstraint.fromJson,
  );

  /// Aperçu calculé **par le serveur** : soit un [plan] complet, soit un [template] à dérouler.
  Future<api.HolidayPlanPreview> preview(
    String holidayId, {
    HolidayPlanSpec? plan,
    String? template,
    String? firstSlot,
  }) => _guard(
    () => _clients.holidayPlanPreviews.apiHolidaysIdplanpreviewPost(
      id: holidayId,
      body: api.HolidayPlanPreviewHolidayPlanPreviewRequest(
        plan: plan?.toJson(),
        template: plan == null ? template : null,
        firstSlot: plan == null ? firstSlot : null,
      ),
    ),
  );

  /// Enregistre le brouillon privé. Hors ligne : mis en file, [OutboxQueuedException].
  Future<api.HolidayPlan> saveDraft(
    String userId,
    String familyId,
    String holidayId, {
    required HolidayPlanSpec plan,
    String? note,
  }) async {
    final request = _version(plan, note);
    final idempotencyKey = const Uuid().v4();
    try {
      return await IdempotencyScope.run(
        idempotencyKey,
        () => _clients.holidayPlans.holidayPlanDraftSave(
          id: holidayId,
          body: request,
        ),
      );
    } on DioException catch (e) {
      if (e.response != null) throw ApiException.fromDio(e);
      await _outbox.enqueue(
        userId: userId,
        method: 'PUT',
        path: '/api/holidays/$holidayId/plan/draft',
        body: request.toJson(),
        xFamilyId: familyId,
        idempotencyKey: idempotencyKey,
      );
      throw const OutboxQueuedException();
    }
  }

  Future<void> discardDraft(String holidayId) => _guard(
    () => _clients.holidayPlans.holidayPlanDraftDiscard(id: holidayId),
  );

  /// Envoie une version à l'autre parent (proposition, réponse ou correction). Réseau requis.
  Future<api.HolidayPlan> send(
    String holidayId, {
    required HolidayPlanSpec plan,
    String? note,
  }) => _once(
    () => _clients.holidayPlans.holidayPlanSend(
      id: holidayId,
      body: _version(plan, note),
    ),
  );

  /// Accepte la version [number] — celle que l'utilisateur a sous les yeux. Réseau requis.
  Future<api.HolidayPlan> accept(String holidayId, int number) => _once(
    () => _clients.holidayPlans.holidayPlanAccept(
      id: holidayId,
      body: api.HolidayPlanHolidayPlanAcceptRequest(number: number),
    ),
  );

  Future<api.HolidayPlan> close(String holidayId) =>
      _once(() => _clients.holidayPlans.holidayPlanClose(id: holidayId));

  /// Applique le planning sans proposition (refusé par le serveur pendant une discussion).
  Future<void> applyDirect(String holidayId, HolidayPlanSpec plan) => _guard(
    () => _clients.holidays.apiHolidaysIdrulePut(
      id: holidayId,
      body: api.SchoolHolidayUpdateRuleRequest(
        kind: 'planned',
        params: plan.toJson(),
      ),
    ),
  );

  /// Note une contrainte. Hors ligne : mise en file, [OutboxQueuedException].
  Future<api.HolidayConstraint> createConstraint(
    String userId,
    String familyId,
    String holidayId, {
    required String kind,
    required String label,
    required String startDate,
    required String endDate,
    required bool needsCustody,
    String? childId,
  }) async {
    final request = api.HolidayConstraintHolidayConstraintRequest(
      kind: kind,
      label: label,
      childId: childId,
      startDate: startDate,
      endDate: endDate,
      needsCustody: needsCustody,
    );
    final idempotencyKey = const Uuid().v4();
    try {
      return await IdempotencyScope.run(
        idempotencyKey,
        () => _clients.holidayConstraints.apiHolidaysIdconstraintsPost(
          id: holidayId,
          body: request,
        ),
      );
    } on DioException catch (e) {
      if (e.response != null) throw ApiException.fromDio(e);
      await _outbox.enqueue(
        userId: userId,
        method: 'POST',
        path: '/api/holidays/$holidayId/constraints',
        body: request.toJson(),
        xFamilyId: familyId,
        idempotencyKey: idempotencyKey,
      );
      throw const OutboxQueuedException();
    }
  }

  Future<void> deleteConstraint(String constraintId) => _guard(
    () => _clients.holidayConstraints.apiHolidayConstraintsIdDelete(
      id: constraintId,
    ),
  );

  api.HolidayPlanHolidayPlanVersionRequest _version(
    HolidayPlanSpec plan,
    String? note,
  ) {
    final trimmed = note?.trim() ?? '';
    return api.HolidayPlanHolidayPlanVersionRequest(
      plan: plan.toJson(),
      note: trimmed.isEmpty ? null : trimmed,
    );
  }

  /// Geste rejouable sans doublon : la clé protège d'un double appui comme d'une réponse perdue.
  Future<T> _once<T>(Future<T> Function() call) =>
      _guard(() => IdempotencyScope.run(const Uuid().v4(), call));

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

final holidayPlanRepositoryProvider = Provider<HolidayPlanRepository>(
  (ref) => HolidayPlanRepository(
    ref.watch(apiClientsProvider),
    ref.watch(readCacheProvider),
    ref.watch(outboxServiceProvider),
  ),
);

/// Planning d'une période de la famille active ; `null` hors ligne sans cache.
final holidayPlanProvider = FutureProvider.family<HolidayPlanView?, String>((
  ref,
  holidayId,
) async {
  final family = ref.watch(familyContextProvider);
  final userId = ref.watch(currentUserIdProvider);
  if (family == null || userId == null || family.isIntact) return null;
  return ref
      .watch(holidayPlanRepositoryProvider)
      .getPlan(userId, family.familyId, holidayId);
});

/// Contraintes notées sur une période (jamais servies au rôle enfant : `403` côté serveur).
final holidayConstraintsProvider =
    FutureProvider.family<CachedResult<api.HolidayConstraint>, String>((
      ref,
      holidayId,
    ) async {
      final family = ref.watch(familyContextProvider);
      final userId = ref.watch(currentUserIdProvider);
      if (family == null || userId == null || family.isIntact) {
        return const CachedResult<api.HolidayConstraint>.unavailable();
      }
      return ref
          .watch(holidayPlanRepositoryProvider)
          .listConstraints(userId, family.familyId, holidayId);
    });
