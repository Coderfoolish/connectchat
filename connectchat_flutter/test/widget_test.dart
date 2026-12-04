import 'package:connectchat_flutter/app/app.dart';
import 'package:connectchat_flutter/features/auth/session.dart';
import 'package:connectchat_flutter/features/chat/domain/repositories/chat_repository.dart';
import 'package:connectchat_flutter/features/chat/presentation/providers/chat_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockChatRepository extends Mock implements ChatRepository {}

class SignedInSession extends SessionController {
  @override
  Future<ChatSession?> build() async =>
      (userId: 'test-user', username: 'integration');

  @override
  Future<void> signOut() async {
    state = const AsyncData(null);
  }
}

void main() {
  testWidgets(
    'opens the room for a valid session and returns to sign-in on logout',
    (tester) async {
      final repository = MockChatRepository();
      when(repository.watchMessages).thenAnswer((_) => Stream.value([]));
      when(repository.watchRemoteChanges)
          .thenAnswer((_) => const Stream.empty());
      when(repository.synchronize).thenAnswer((_) async {});

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sessionProvider.overrideWith(SignedInSession.new),
            chatRepositoryProvider.overrideWithValue(repository),
          ],
          child: const ConnectChatApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ConnectChat'), findsOneWidget);
      expect(find.text('Chưa có tin nhắn'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);

      await tester.tap(find.byTooltip('Đăng xuất'));
      await tester.pumpAndSettle();
      expect(find.text('Đăng nhập'), findsWidgets);
      expect(find.text('Tiếp tục với Google'), findsOneWidget);
      expect(find.text('Chưa có tin nhắn'), findsNothing);

      await tester.tap(find.text('Tạo tài khoản'));
      await tester.pumpAndSettle();
      expect(find.text('Gửi mã xác minh'), findsOneWidget);
    },
  );
}
