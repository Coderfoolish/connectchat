import 'package:connectchat_client/connectchat_client.dart';

import '../../../../core/database/chat_database.dart';
import '../../domain/entities/message.dart';

Message toDomain(LocalMessage row) => Message(
  clientId: row.clientId,
  author: row.author,
  body: row.body,
  createdAt: row.createdAt,
  serverId: row.serverId,
);

LocalMessage toLocal(ChatMessage message) => LocalMessage(
  clientId: message.clientId,
  author: message.author,
  body: message.body,
  createdAt: message.createdAt,
  serverId: message.id!,
);
