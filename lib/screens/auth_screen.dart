import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/validators.dart';
import '../providers/auth_provider.dart';
import '../widgets/content_width.dart';

/// Giriş ve kayıt ekranı; ikisi aynı formu kullanır.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _registering = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _switchMode() {
    context.read<AuthProvider>().clearError();
    setState(() => _registering = !_registering);
  }

  /// Alanların hepsi geçerliyse isteği gönderir. Başarılı olursa ekranı
  /// değiştirmeye gerek yoktur: `app.dart` oturumu görüp ana ekranı açar.
  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    if (_registering) {
      auth.signUp(_name.text, _email.text, _password.text);
    } else {
      auth.signIn(_email.text, _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ContentWidth(
              maxWidth: 440,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    _buildHeader(),
                    if (_registering)
                      _buildField('Ad', Icons.person, _name, Validators.name),
                    _buildField(
                      'E-posta',
                      Icons.mail,
                      _email,
                      Validators.email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    _buildField(
                      'Şifre',
                      Icons.lock,
                      _password,
                      _registering
                          ? Validators.newPassword
                          : Validators.existingPassword,
                      obscureText: true,
                    ),
                    if (auth.error != null)
                      Text(
                        auth.error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    FilledButton(
                      onPressed: auth.busy ? null : _submit,
                      child: Text(
                        auth.busy
                            ? 'Bekle...'
                            : _registering
                            ? 'Kayıt ol'
                            : 'Giriş yap',
                      ),
                    ),
                    TextButton(
                      onPressed: auth.busy ? null : _switchMode,
                      child: Text(
                        _registering
                            ? 'Zaten hesabın var mı? Giriş yap'
                            : 'Hesabın yok mu? Kayıt ol',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() => Container(
    padding: const EdgeInsets.all(24),
    decoration: panelDecoration,
    child: const Text(
      '🎬 Weatherly\nHavaya ve ruh haline göre film önerileri',
      style: TextStyle(color: Colors.white, fontSize: 18),
    ),
  );

  Widget _buildField(
    String label,
    IconData icon,
    TextEditingController controller,
    String? Function(String?) validator, {
    bool obscureText = false,
    TextInputType? keyboardType,
  }) => TextFormField(
    // Alan eklenip çıkınca Flutter doğru kutuyu tanısın.
    key: ValueKey(label),
    controller: controller,
    validator: validator,
    obscureText: obscureText,
    keyboardType: keyboardType,
    textInputAction: obscureText ? TextInputAction.done : TextInputAction.next,
    onFieldSubmitted: obscureText ? (_) => _submit() : null,
    decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
  );
}
