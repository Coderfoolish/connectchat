import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/auth_screen.dart';
import '../features/auth/session.dart';
import '../features/chat/presentation/screens/chat_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SessionGate()),
  ],
);

class SessionGate extends ConsumerWidget {
  const SessionGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(sessionProvider)
        .when(
          skipLoadingOnRefresh: false,
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (_, _) => Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Không thể kiểm tra phiên. Hãy kiểm tra kết nối.'),
                  TextButton(
                    onPressed: () => ref.invalidate(sessionProvider),
                    child: const Text('Thử lại'),
                  ),
                  TextButton(
                    onPressed: () =>
                        ref.read(sessionProvider.notifier).signOut(),
                    child: const Text('Đăng xuất'),
                  ),
                ],
              ),
            ),
          ),
          data: (session) {
            if (session == null) return const AuthScreen();
            if (session.username == null) {
              return const AuthScreen(
                key: ValueKey('profile'),
                createProfile: true,
              );
            }
            return ChatScreen(
              key: ValueKey(session.userId),
              username: session.username!,
            );
          },
        );
  }
}
