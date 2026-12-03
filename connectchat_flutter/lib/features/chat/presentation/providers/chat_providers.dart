import 'dart:async';

import 'package:connectchat_client/connectchat_client.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

import '../../../../core/database/chat_database.dart';
import '../../data/repositories/drift_chat_repository.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';

final chatDatabaseProvider = Provider<ChatDatabase>((ref) {
  final database = ChatDatabase(
    driftDatabase(
      name: 'connectchat',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.dart.js'),
      ),
    ),
  );
  ref.onDispose(() => unawaited(database.close()));
  return database;
});

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  const serverUrl = String.fromEnvironment(
    'CONNECTCHAT_SERVER_URL',
    defaultValue: 'http://localhost:8080/',
  );
  final client = Client(serverUrl)
    ..connectivityMonitor = FlutterConnectivityMonitor();
  ref.onDispose(client.close);
  return DriftChatRepository(ref.watch(chatDatabaseProvider), client);
});

final messagesProvider = StreamProvider<List<Message>>((ref) {
  return ref.watch(chatRepositoryProvider).watchMessages();
});

enum SyncStatus { connecting, synced, offline }

final chatViewModelProvider = NotifierProvider<ChatViewModel, SyncStatus>(
  ChatViewModel.new,
);

class ChatViewModel extends Notifier<SyncStatus> {
  late ChatRepository _repository;
  StreamSubscription<void>? _remote;
  bool _disposed = false;

  @override
  SyncStatus build() {
    _repository = ref.watch(chatRepositoryProvider);
    _disposed = false;
    final retry = Timer.periodic(const Duration(seconds: 5), (_) {
      _connect();
      unawaited(sync());
    });
    ref.onDispose(() {
      _disposed = true;
      retry.cancel();
      unawaited(_remote?.cancel());
      _remote = null;
    });
    unawaited(
      Future.microtask(() async {
        if (_disposed) return;
        _connect();
        await sync();
      }),
    );
    return SyncStatus.connecting;
  }

  void _connect() {
    _remote ??= _repository.watchRemoteChanges().listen(
      (_) => unawaited(sync()),
      onError: (Object error, StackTrace stackTrace) {
        if (!_disposed) state = SyncStatus.offline;
      },
      onDone: () => _remote = null,
      cancelOnError: false,
    );
  }

  Future<void> sync() async {
    try {
      await _repository.synchronize();
      if (!_disposed) state = SyncStatus.synced;
    } catch (_) {
      if (!_disposed) state = SyncStatus.offline;
    }
  }

  Future<void> send(String author, String body) async {
    await _repository.enqueue(author, body);
    if (!_disposed) unawaited(sync());
  }
}
