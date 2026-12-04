import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';
import 'package:serverpod_auth_idp_server/providers/google.dart';

import 'package:connectchat_server/src/generated/endpoints.dart';
import 'package:connectchat_server/src/generated/protocol.dart';

Future<void> main(List<String> args) async {
  final pod = Serverpod(args, Protocol(), Endpoints());
  pod.initializeAuthServices(
    tokenManagerBuilders: [JwtConfigFromPasswords()],
    identityProviderBuilders: [
      ServerpodCloudEmailIdpConfig(appDisplayName: 'ConnectChat'),
      if (pod.getPassword('googleClientSecret')?.isNotEmpty ?? false)
        GoogleIdpConfigFromPasswords(),
    ],
  );
  await pod.start();
}
