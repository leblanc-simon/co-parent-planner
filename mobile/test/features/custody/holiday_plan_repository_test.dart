import 'dart:convert';

import 'package:coparentplanner/core/error/api_exception.dart';
import 'package:coparentplanner/core/network/api_clients.dart';
import 'package:coparentplanner/core/network/interceptors/idempotency_interceptor.dart';
import 'package:coparentplanner/core/storage/drift/database.dart';
import 'package:coparentplanner/core/sync/outbox_queued_exception.dart';
import 'package:coparentplanner/core/sync/outbox_service.dart';
import 'package:coparentplanner/core/sync/read_cache.dart';
import 'package:coparentplanner/features/custody/application/holiday_plan_spec.dart';
import 'package:coparentplanner/features/custody/data/holiday_plan_repository.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/scripted_adapter.dart';

/// Contrat HTTP et régimes hors ligne du planning des vacances (spec §9) : les lectures se
/// replient sur le cache, brouillon et contraintes passent par l'outbox, et les gestes qui
/// engagent l'autre parent exigent le réseau.
void main() {
  late ScriptedAdapter adapter;
  late AppDatabase db;
  late OutboxService outbox;
  var online = true;

  const planJson = {
    'id': 'h1',
    'state': 'awaiting_me',
    'ruleKind': null,
    'currentPlan': null,
    'canNegotiate': true,
    'canPropose': true,
    'discussion': null,
    'draft': null,
  };

  final spec = HolidayPlanSpec.fromJson(const {
    'template': 'bespoke',
    'firstSlot': 'A',
    'handovers': [
      {'date': '2026-07-08', 'time': null},
    ],
  });

  HolidayPlanRepository repo(
    (int, Object?) Function(RequestOptions) responder,
  ) {
    online = true;
    adapter = ScriptedAdapter((options) {
      if (!online) {
        throw DioException.connectionError(
          requestOptions: options,
          reason: 'hors ligne',
        );
      }
      return responder(options);
    });
    final dio = Dio(BaseOptions(baseUrl: 'http://test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(IdempotencyInterceptor());
    db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    outbox = OutboxService(dao: db.outboxDao, dio: dio);

    return HolidayPlanRepository(
      ApiClients(dio),
      ReadCache(db.cacheDao),
      outbox,
    );
  }

  /// Corps tel qu'il part sur le fil : selon l'opération, le client généré remet à Dio une
  /// chaîne JSON ou un objet à sérialiser.
  Map<String, Object?> bodyOf(RequestOptions options) {
    final data = options.data;
    final decoded = jsonDecode(data is String ? data : jsonEncode(data));
    return (decoded as Map).cast<String, Object?>();
  }

  test(
    'le planning se relit hors ligne depuis le dernier état connu',
    () async {
      final plans = repo((_) => (200, planJson));

      final fresh = await plans.getPlan('u', 'f1', 'h1');
      expect(fresh!.stale, isFalse);
      expect(fresh.plan.state, 'awaiting_me');

      online = false;
      final cached = await plans.getPlan('u', 'f1', 'h1');
      expect(cached!.stale, isTrue);
      expect(cached.plan.canNegotiate, isTrue);
      // Une autre période n'a rien en cache : état indisponible, pas un planning vide.
      expect(await plans.getPlan('u', 'f1', 'h2'), isNull);
    },
  );

  test('un refus du serveur n\'est jamais masqué par le cache', () async {
    final plans = repo((_) => (403, {'detail': 'Interdit'}));

    await expectLater(
      plans.getPlan('u', 'f1', 'h1'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 403)),
    );
  });

  test('aperçu : un planning complet prime sur le modèle', () async {
    final plans = repo(
      (_) => (
        200,
        {
          'id': 'h1',
          'plan': {
            'template': 'bespoke',
            'firstSlot': 'A',
            'handovers': <Object?>[],
          },
          'countA': 4,
          'countB': 3,
        },
      ),
    );

    final preview = await plans.preview('h1', plan: spec, template: 'by_month');
    final sent = bodyOf(adapter.requests.single);

    expect(adapter.requests.single.path, '/api/holidays/h1/plan/preview');
    expect(sent['plan'], spec.toJson());
    expect(sent['template'], isNull);
    expect(preview.countA, 4);

    await plans.preview('h1', template: 'fortnights', firstSlot: 'B');
    final second = bodyOf(adapter.requests.last);
    expect(second['template'], 'fortnights');
    expect(second['firstSlot'], 'B');
  });

  test('brouillon hors ligne : mis en file, rejoué avec la même clé', () async {
    final plans = repo((_) => (200, planJson));
    online = false;

    await expectLater(
      plans.saveDraft('u', 'f1', 'h1', plan: spec, note: '  À relire  '),
      throwsA(isA<OutboxQueuedException>()),
    );
    final queued = await outbox.localEntries('u');
    expect(queued.single.method, 'PUT');
    expect(queued.single.path, '/api/holidays/h1/plan/draft');
    expect((jsonDecode(queued.single.body!) as Map)['note'], 'À relire');
    final key = adapter.requests.single.headers['Idempotency-Key'];
    expect(key, queued.single.idempotencyKey);

    online = true;
    await outbox.flush('u');
    expect(adapter.requests.last.method, 'PUT');
    expect(adapter.requests.last.headers['Idempotency-Key'], key);
    expect(await outbox.localEntries('u'), isEmpty);
  });

  test('contrainte hors ligne : mise en file elle aussi', () async {
    final plans = repo((_) => (201, {'id': 'c1'}));
    online = false;

    await expectLater(
      plans.createConstraint(
        'u',
        'f1',
        'h1',
        kind: 'stay',
        label: 'Camp',
        startDate: '2026-07-10',
        endDate: '2026-07-17',
        needsCustody: true,
      ),
      throwsA(isA<OutboxQueuedException>()),
    );
    final queued = await outbox.localEntries('u');
    expect(queued.single.path, '/api/holidays/h1/constraints');
    expect((jsonDecode(queued.single.body!) as Map)['needsCustody'], isTrue);
  });

  test(
    'envoi, acceptation, clôture : réseau obligatoire, rien en file',
    () async {
      final plans = repo((_) => (200, planJson));
      online = false;

      for (final call in [
        () => plans.send('h1', plan: spec),
        () => plans.accept('h1', 2),
        () => plans.close('h1'),
        () => plans.applyDirect('h1', spec),
      ]) {
        await expectLater(
          call(),
          throwsA(
            isA<ApiException>().having(
              (e) => e.isConnectionFailure,
              'panne réseau',
              isTrue,
            ),
          ),
        );
      }
      expect(await outbox.localEntries('u'), isEmpty);
    },
  );

  test(
    'accepter envoie le numéro lu, envoyer un mot vide ne l\'envoie pas',
    () async {
      final plans = repo((_) => (200, planJson));

      await plans.accept('h1', 2);
      expect(adapter.requests.last.path, '/api/holidays/h1/plan/accept');
      expect(bodyOf(adapter.requests.last)['number'], 2);
      expect(adapter.requests.last.headers['Idempotency-Key'], isNotNull);

      await plans.send('h1', plan: spec, note: '   ');
      expect(adapter.requests.last.path, '/api/holidays/h1/plan/versions');
      expect(bodyOf(adapter.requests.last)['note'], isNull);

      await plans.applyDirect('h1', spec);
      expect(adapter.requests.last.path, '/api/holidays/h1/rule');
      expect(bodyOf(adapter.requests.last)['kind'], 'planned');
    },
  );

  test('une version dépassée remonte en 409', () async {
    final plans = repo((_) => (409, {'detail': 'La proposition a changé.'}));

    await expectLater(
      plans.accept('h1', 1),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 409)),
    );
  });
}
