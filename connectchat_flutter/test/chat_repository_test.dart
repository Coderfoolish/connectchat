import 'package:connectchat_client/connectchat_client.dart';
import 'package:connectchat_flutter/core/database/chat_database.dart';
import 'package:connectchat_flutter/features/chat/data/repositories/drift_chat_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockClient extends Mock implements Client {}

class MockMessageEndpoint extends Mock implements EndpointMessage {}

void main() {
  test(
    'preserves an offline send and reconciles the same row on retry',
    () async {
      final db = ChatDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final client = MockClient();
      final endpoint = MockMessageEndpoint();
      when(() => client.message).thenReturn(endpoint);
      final repository = DriftChatRepository(db, client);

      await repository.enqueue('An', 'Hello');
      final pending = (await repository.watchMessages().first).single;
      expect(pending.serverId, isNull);
      when(() => endpoint.send(pending.clientId, 'An', 'Hello'))
          .thenThrow(StateError('Offline'));
      await expectLater(repository.synchronize(), throwsStateError);
      expect((await repository.watchMessages().first).single, pending);

      final confirmed = ChatMessage(
        id: 9,
        clientId: pending.clientId,
        author: 'An',
        body: 'Hello',
        createdAt: DateTime.utc(2026),
      );
      when(() => endpoint.send(pending.clientId, 'An', 'Hello'))
          .thenAnswer((_) async => confirmed);
      when(() => endpoint.history(0)).thenAnswer((_) async => [confirmed]);
      when(() => endpoint.history(9)).thenAnswer((_) async => []);

      await repository.synchronize();
      await repository.synchronize();
      final result = (await repository.watchMessages().first).single;
      expect(result.serverId, 9);
      expect(result.clientId, pending.clientId);
      verify(() => endpoint.history(9)).called(1);
    },
  );
}
