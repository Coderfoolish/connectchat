import 'package:connectchat_client/connectchat_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:serverpod_auth_core_flutter/serverpod_auth_core_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

final serverClientProvider = Provider<Client>((ref) {
  const serverUrl = String.fromEnvironment(
    'CONNECTCHAT_SERVER_URL',
    defaultValue: 'http://localhost:8080/',
  );
  final client = Client(serverUrl)
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager();
  ref.onDispose(client.close);
  return client;
});

typedef ChatSession = ({String userId, String? username});

final sessionProvider = AsyncNotifierProvider<SessionController, ChatSession?>(
  SessionController.new,
  retry: (_, _) => null,
);

class SessionController extends AsyncNotifier<ChatSession?> {
  Client get _client => ref.read(serverClientProvider);
  Future<void>? _googleInitialization;

  @override
  Future<ChatSession?> build() async {
    final client = ref.watch(serverClientProvider);
    final auth = client.authSessionManager;
    final changes = auth.authInfoListenable;
    void handleSignOut() {
      if (!auth.isAuthenticated && state.value != null) {
        state = const AsyncData(null);
      }
    }

    changes.addListener(handleSignOut);
    ref.onDispose(() => changes.removeListener(handleSignOut));
    if (!await auth.initialize()) {
      throw StateError('Could not validate session');
    }
    return _loadSession();
  }

  Future<ChatSession?> _loadSession() async {
    final id = _client.authSessionManager.authInfo?.authUserId;
    if (id == null) return null;
    final username = await _client.profile.me();
    if (_client.authSessionManager.authInfo?.authUserId != id) return null;
    return (userId: id.toString(), username: username);
  }

  Future<void> _signIn(Future<AuthSuccess> request) async {
    final auth = await request;
    await _client.authSessionManager.updateSignedInUser(auth);
    state = await AsyncValue.guard(_loadSession);
  }

  Future<void> signIn(String email, String password) =>
      _signIn(_client.emailIdp.login(email: email, password: password));

  Future<void> signInWithGoogle() async {
    const clientId = String.fromEnvironment(
      'GOOGLE_SERVER_CLIENT_ID',
      defaultValue: '531660025168-q9cdndmal5b6sdg9lta7ns978ne91fis.apps.googleusercontent.com',
    );
    final google = GoogleSignIn.instance;
    try {
      await (_googleInitialization ??= google.initialize(
        serverClientId: clientId,
      ));
    } catch (_) {
      _googleInitialization = null;
      rethrow;
    }
    try {
      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw StateError('Google did not return an ID token');
      }
      await _signIn(
        _client.googleIdp.login(idToken: idToken, accessToken: null),
      );
    } on GoogleSignInException catch (error) {
      if (error.code != GoogleSignInExceptionCode.canceled) rethrow;
    }
  }

  Future<UuidValue> startRegistration(String email) =>
      _client.emailIdp.startRegistration(email: email);

  Future<String> verifyRegistration(UuidValue request, String code) =>
      _client.emailIdp.verifyRegistrationCode(
        accountRequestId: request,
        verificationCode: code,
      );

  Future<void> register(String token, String password) => _signIn(
    _client.emailIdp.finishRegistration(
      registrationToken: token,
      password: password,
    ),
  );

  Future<bool> createProfile(String username) async {
    final current = state.value!;
    final created = await _client.profile.create(username);
    if (created == null) return false;
    if (state.value?.userId == current.userId) {
      state = AsyncData((userId: current.userId, username: created));
    }
    return true;
  }

  Future<void> signOut() async {
    await _client.authSessionManager.signOutDevice();
    state = const AsyncData(null);
    if (_googleInitialization != null) await GoogleSignIn.instance.signOut();
  }
}
