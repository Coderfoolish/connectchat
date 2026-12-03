import '../entities/message.dart';

abstract interface class ChatRepository {
  Stream<List<Message>> watchMessages();
  Stream<void> watchRemoteChanges();
  Future<void> enqueue(String author, String body);
  Future<void> synchronize();
}
