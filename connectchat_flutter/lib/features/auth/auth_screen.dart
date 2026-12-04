import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'session.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, this.createProfile = false});

  final bool createProfile;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  final _username = TextEditingController();
  bool _register = false;
  bool _busy = false;
  String? _error;
  UuidValue? _request;
  String? _registrationToken;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _code.dispose();
    _username.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action, String failure) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (_) {
      if (mounted) setState(() => _error = failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    final session = ref.read(sessionProvider.notifier);
    if (widget.createProfile) {
      await _run(() async {
        if (!await session.createProfile(_username.text) && mounted) {
          setState(() => _error = 'Username đã được sử dụng.');
        }
      }, 'Không thể lưu hồ sơ. Vui lòng thử lại.');
    } else if (!_register) {
      await _run(
        () => session.signIn(_email.text.trim(), _password.text),
        'Không thể đăng nhập. Hãy kiểm tra email, mật khẩu và kết nối.',
      );
    } else if (_request == null) {
      await _run(() async {
        final request = await session.startRegistration(_email.text.trim());
        if (mounted) setState(() => _request = request);
      }, 'Không thể gửi mã xác minh. Vui lòng thử lại.');
    } else {
      await _run(() async {
        final token = _registrationToken ??= await session.verifyRegistration(
          _request!,
          _code.text.trim(),
        );
        await session.register(token, _password.text);
      }, 'Không thể đăng ký. Hãy kiểm tra mã xác minh hoặc yêu cầu mã mới.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.createProfile
        ? 'Tạo hồ sơ'
        : _register
        ? 'Đăng ký'
        : 'Đăng nhập';
    final waitingForCode = _register && _request != null;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: AutofillGroup(
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.createProfile)
                        TextFormField(
                          enabled: !_busy,
                          controller: _username,
                          decoration: const InputDecoration(
                            labelText: 'Username',
                            helperText:
                                '3–24 ký tự, gồm chữ cái ASCII, số hoặc dấu _',
                          ),
                          validator: (value) =>
                              RegExp(r'^[a-zA-Z0-9_]{3,24}$')
                                  .hasMatch(value!.trim())
                              ? null
                              : 'Username không hợp lệ.',
                        )
                      else ...[
                        TextFormField(
                          enabled: !_busy && !waitingForCode,
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(labelText: 'Email'),
                          validator: (value) => value!.trim().contains('@')
                              ? null
                              : 'Nhập email hợp lệ.',
                        ),
                        if (waitingForCode)
                          TextFormField(
                            enabled: !_busy && _registrationToken == null,
                            controller: _code,
                            autofillHints: const [AutofillHints.oneTimeCode],
                            decoration: const InputDecoration(
                              labelText: 'Mã xác minh',
                            ),
                            validator: (value) => value!.trim().isEmpty
                                ? 'Nhập mã xác minh.'
                                : null,
                          ),
                        if (!_register || waitingForCode)
                          TextFormField(
                            enabled: !_busy,
                            controller: _password,
                            obscureText: true,
                            autofillHints: [
                              _register
                                  ? AutofillHints.newPassword
                                  : AutofillHints.password,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Mật khẩu',
                            ),
                            validator: (value) {
                              if (value!.isEmpty) return 'Nhập mật khẩu.';
                              if (_register &&
                                  (value.length < 8 || value.trim() != value)) {
                                return 'Dùng ít nhất 8 ký tự, bỏ khoảng trắng ở hai đầu.';
                              }
                              return null;
                            },
                          ),
                      ],
                      const SizedBox(height: 16),
                      if (_error case final error?)
                        Text(
                          error,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      if (_busy) const LinearProgressIndicator(),
                      FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: Text(
                          widget.createProfile
                              ? 'Lưu hồ sơ'
                              : _register && !waitingForCode
                              ? 'Gửi mã xác minh'
                              : title,
                        ),
                      ),
                      if (widget.createProfile)
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () => _run(
                                  ref.read(sessionProvider.notifier).signOut,
                                  'Không thể đăng xuất. Vui lòng thử lại.',
                                ),
                          child: const Text('Đăng xuất'),
                        )
                      else ...[
                        if (!kIsWeb &&
                            defaultTargetPlatform == TargetPlatform.android)
                          OutlinedButton(
                            onPressed: _busy
                                ? null
                                : () => _run(
                                    ref
                                        .read(sessionProvider.notifier)
                                        .signInWithGoogle,
                                    'Không thể đăng nhập bằng Google. Vui lòng thử lại.',
                                  ),
                            child: const Text('Tiếp tục với Google'),
                          ),
                        if (waitingForCode)
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => setState(() {
                                    _request = null;
                                    _registrationToken = null;
                                    _code.clear();
                                    _error = null;
                                  }),
                            child: const Text('Yêu cầu mã mới'),
                          ),
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () => setState(() {
                                  _register = !_register;
                                  _request = null;
                                  _registrationToken = null;
                                  _code.clear();
                                  _password.clear();
                                  _error = null;
                                }),
                          child: Text(
                            _register
                                ? 'Đã có tài khoản? Đăng nhập'
                                : 'Tạo tài khoản',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
