import 'package:connectchat_client/connectchat_client.dart';
import 'package:connectchat_flutter/app/app.dart';
import 'package:connectchat_flutter/features/auth/session.dart';
import 'package:connectchat_flutter/core/database/chat_database.dart';
import 'package:connectchat_flutter/features/chat/data/repositories/drift_chat_repository.dart';
import 'package:connectchat_flutter/features/chat/presentation/providers/chat_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class OfflineClient extends Mock implements Client {}

class OfflineEndpoint extends Mock implements EndpointMessage {}

class SignedInSession extends SessionController {
  @override
  Future<ChatSession?> build() async =>
      (userId: 'test-user', username: 'integration');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows a locally stored message while offline', (tester) async {
    final db = ChatDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final client = OfflineClient();
    final endpoint = OfflineEndpoint();
    when(() => client.message).thenReturn(endpoint);
    when(endpoint.watch).thenAnswer((_) => const Stream.empty());
    when(() => endpoint.history(any())).thenThrow(StateError('Offline'));
    when(() => endpoint.send(any(), any(), any()))
        .thenThrow(StateError('Offline'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(SignedInSession.new),
          chatRepositoryProvider.overrideWithValue(
            DriftChatRepository(db, client),
          ),
        ],
        child: const ConnectChatApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Offline test');
    await tester.tap(find.byTooltip('Gửi'));
    await tester.pumpAndSettle();

    expect(find.text('Offline test'), findsOneWidget);
    expect(find.byTooltip('Đang chờ đồng bộ'), findsOneWidget);
  });
}
