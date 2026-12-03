import 'package:connectchat_flutter/app/app.dart';
import 'package:connectchat_flutter/features/chat/domain/repositories/chat_repository.dart';
import 'package:connectchat_flutter/features/chat/presentation/providers/chat_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockChatRepository extends Mock implements ChatRepository {}

void main() {
  testWidgets('renders the room using the repository stream', (tester) async {
    final repository = MockChatRepository();
    when(repository.watchMessages).thenAnswer((_) => Stream.value([]));
    when(repository.watchRemoteChanges).thenAnswer((_) => const Stream.empty());
    when(repository.synchronize).thenAnswer((_) async {});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [chatRepositoryProvider.overrideWithValue(repository)],
        child: const ConnectChatApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ConnectChat'), findsOneWidget);
    expect(find.text('Chưa có tin nhắn'), findsOneWidget);
  });
}
