import 'dart:async';

import 'package:coparentplanner/core/push/push_gateway.dart';

/// Passerelle push pilotable (Lot 11) : `flutter test` n'a pas de Firebase.
class FakePushGateway implements PushGateway {
  FakePushGateway({
    this.current = PushPermission.notDetermined,
    this.onRequest = PushPermission.granted,
    this.currentFid = 'fid-initial',
    this.initial,
  });

  /// Permission rendue par [permission].
  PushPermission current;

  /// Réponse de l'utilisateur à l'invite système.
  PushPermission onRequest;

  /// FID rendu par [register] ; `null` = inscription impossible.
  String? currentFid;
  PushMessage? initial;

  int requests = 0;
  int registrations = 0;
  int unregistrations = 0;

  /// Comme le SDK : une inscription réussie est aussi annoncée sur ce flux.
  final StreamController<String> registered = StreamController.broadcast();
  final StreamController<String> unregistered = StreamController.broadcast();
  final StreamController<PushMessage> foreground = StreamController.broadcast();
  final StreamController<PushMessage> opened = StreamController.broadcast();

  @override
  bool get isAvailable => current != PushPermission.unavailable;

  @override
  Future<PushPermission> permission() async => current;

  @override
  Future<PushPermission> requestPermission() async {
    requests++;
    if (current == PushPermission.notDetermined) current = onRequest;
    return current;
  }

  @override
  Future<String?> register() async {
    registrations++;
    final fid = currentFid;
    if (fid != null) registered.add(fid);
    return fid;
  }

  @override
  Future<void> unregister() async {
    unregistrations++;
    final fid = currentFid;
    currentFid = null;
    if (fid != null) unregistered.add(fid);
  }

  @override
  Stream<String> get onRegistered => registered.stream;

  @override
  Stream<String> get onUnregistered => unregistered.stream;

  @override
  Stream<PushMessage> get onForegroundMessage => foreground.stream;

  @override
  Stream<PushMessage> get onOpened => opened.stream;

  @override
  Future<PushMessage?> initialMessage() async => initial;
}
