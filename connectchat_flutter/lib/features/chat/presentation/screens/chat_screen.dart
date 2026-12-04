import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../auth/session.dart';
import '../providers/chat_providers.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.username});

  final String username;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _body = TextEditingController();
  bool _saving = false;
  bool _signingOut = false;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final author = widget.username;
    final body = _body.text.trim();
    if (_saving || author.isEmpty || body.isEmpty) return;
    setState(() => _saving = true);
    try {
      await ref.read(chatViewModelProvider.notifier).send(author, body);
      if (mounted && _body.text.trim() == body) _body.clear();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Không thể lưu tin nhắn')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _signOut() async {
    setState(() => _signingOut = true);
    try {
      await ref.read(sessionProvider.notifier).signOut();
    } catch (_) {
      if (!mounted) return;
      setState(() => _signingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể đăng xuất. Vui lòng thử lại.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(messagesProvider);
    final status = ref.watch(chatViewModelProvider);
    final statusLabel = switch (status) {
      SyncStatus.connecting => 'Đang kết nối',
      SyncStatus.synced => 'Đã đồng bộ',
      SyncStatus.offline => 'Ngoại tuyến',
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('ConnectChat'),
        actions: [
          IconButton(
            tooltip: 'Đăng xuất',
            icon: const Icon(Icons.logout),
            onPressed: _signingOut ? null : _signOut,
          ),
          Center(child: Text(statusLabel)),
          IconButton(
            tooltip: 'Đồng bộ lại',
            icon: const Icon(Icons.sync),
            onPressed: () =>
                unawaited(ref.read(chatViewModelProvider.notifier).sync()),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListTile(title: Text(widget.username)),
                Expanded(
                  child: messages.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stack) => const Center(
                      child: Text('Không thể đọc tin nhắn trên thiết bị'),
                    ),
                    data: (items) {
                      if (items.isEmpty) {
                        return const Center(child: Text('Chưa có tin nhắn'));
                      }
                      return ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final message = items[items.length - 1 - index];
                          return ListTile(
                            title: Text(message.author),
                            subtitle: Text(message.body),
                            trailing: message.serverId == null
                                ? const Tooltip(
                                    message: 'Đang chờ đồng bộ',
                                    child: Icon(Icons.schedule),
                                  )
                                : null,
                          );
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _body,
                          maxLength: 2000,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => unawaited(_send()),
                          decoration: const InputDecoration(
                            labelText: 'Tin nhắn',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      IconButton.filled(
                        onPressed: _saving ? null : () => unawaited(_send()),
                        tooltip: 'Gửi',
                        icon: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
