import 'package:serverpod/serverpod.dart';

import 'package:connectchat_server/src/generated/endpoints.dart';
import 'package:connectchat_server/src/generated/protocol.dart';

Future<void> main(List<String> args) async {
  final pod = Serverpod(args, Protocol(), Endpoints());
  await pod.start();
}
