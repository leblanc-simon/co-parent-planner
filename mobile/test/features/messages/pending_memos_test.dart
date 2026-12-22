import 'dart:convert';

import 'package:coparentplanner/api/generated/exports.dart' as api;
import 'package:coparentplanner/core/network/api_clients.dart';
import 'package:coparentplanner/core/network/interceptors/idempotency_interceptor.dart';
import 'package:coparentplanner/core/storage/drift/database.dart';
import 'package:coparentplanner/core/sync/outbox_queued_exception.dart';
import 'package:coparentplanner/core/sync/outbox_service.dart';
import 'package:coparentplanner/core/sync/outbox_status.dart';
import 'package:coparentplanner/core/sync/pending_local.dart';
import 'package:coparentplanner/core/sync/read_cache.dart';
import 'package:coparentplanner/features/messages/data/exchanges_repository.dart';
import 'package:coparentplanner/features/messages/data/pending_memos.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/scripted_adapter.dart';

const _me = (membershipId: 'm-claire', name: 'Claire', color: '#C2643D');

OutboxEntry _entry(String id, String path, Map<String, dynamic>? body) =>
    OutboxEntry(
      id: id,
      userId: 'u',
      method: 'POST',
      path: path,
      body: body == null ? null : jsonEncode(body),
      headers: null,
      idempotencyKey: 'k-$id',
      createdAt: DateTime.utc(2026, 12, 12, 8),
      status: OutboxStatus.pending,
      attempts: 0,
      lastError: null,
    );

void main() {
  group('applyPendingToMemos — effet optimiste des gestes hors ligne', () {
    const server = [
      api.Exchange(
        id: 'memo-1',
        nature: 'memo',
        body: 'Pull rouge oublié.',
        canAcknowledge: true,
        messages: [api.MessageView(id: 'r1', text: 'Je le rapporte.')],
      ),
    ];

    test('un mot en file apparaît en tête, marqué « en attente »', () {
      final memos = applyPendingToMemos(
        server,
        [
          _entry('e1', exchangesCreatePath('f1'), {
            'nature': 'memo',
            'body': 'Sac de piscine.',
            'childId': null,
          }),
        ],
        familyId: 'f1',
        me: _me,
      );
      expect(memos.map((m) => m.id), [PendingLocal.id('e1'), 'memo-1']);
      expect(memos.first.body, 'Sac de piscine.');
      expect(memos.first.authorName, 'Claire');
    });

    test('un sujet en file, ou une autre famille, ne devient pas un mot', () {
      final memos = applyPendingToMemos(
        server,
        [
          _entry('e1', exchangesCreatePath('f1'), {
            'nature': 'topic',
            'title': 'Stage',
          }),
          _entry('e2', exchangesCreatePath('f2'), {
            'nature': 'memo',
            'body': 'Ailleurs',
          }),
        ],
        familyId: 'f1',
        me: _me,
      );
      expect(memos.map((m) => m.id), ['memo-1']);
    });

    test('une réponse en file rejoint le fil, un accusé retire le bouton', () {
      final memos = applyPendingToMemos(
        server,
        [
          _entry('e1', exchangeRepliesPath('memo-1'), {'text': 'Merci !'}),
          _entry('e2', exchangeAcknowledgePath('memo-1'), null),
        ],
        familyId: 'f1',
        me: _me,
      );
      final memo = memos.single;
      expect(memo.messages!.map((m) => m.text), ['Je le rapporte.', 'Merci !']);
      expect(memo.messages!.last.id, PendingLocal.id('e1'));
      expect(memo.canAcknowledge, isFalse);
      expect(memo.myAcknowledgedAt, isNotNull);
    });
  });

  test(
    'un mot écrit hors ligne est rejoué une seule fois, avec la même clé',
    () async {
      var online = false;
      final adapter = ScriptedAdapter((options) {
        if (!online) {
          throw DioException.connectionError(
            requestOptions: options,
            reason: 'hors ligne',
          );
        }
        return (201, {'id': 'memo-9', 'nature': 'memo'});
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://test'))
        ..httpClientAdapter = adapter
        ..interceptors.add(IdempotencyInterceptor());
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final outbox = OutboxService(dao: db.outboxDao, dio: dio);
      final repo = ExchangesRepository(
        ApiClients(dio),
        ReadCache(db.cacheDao),
        outbox,
      );

      await expectLater(
        repo.createMemo('u', 'f1', body: 'Sac de piscine.'),
        throwsA(isA<OutboxQueuedException>()),
      );
      final offlineKey = adapter.requests.single.headers['Idempotency-Key'];

      online = true;
      await Future.wait([outbox.flush('u'), outbox.flush('u')]);
      await outbox.flush('u');

      final posts = adapter.requests
          .where(
            (r) =>
                r.method == 'POST' &&
                r.path.endsWith('/api/families/f1/exchanges'),
          )
          .toList();
      expect(
        posts,
        hasLength(2),
        reason: 'la tentative hors ligne, puis un seul rejeu',
      );
      expect(posts.last.headers['Idempotency-Key'], offlineKey);
      expect(posts.last.data, containsPair('nature', 'memo'));
      expect(await db.outboxDao.pendingEntries('u'), isEmpty);
    },
  );
}
