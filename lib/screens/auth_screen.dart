import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/validators.dart';
import '../providers/auth_provider.dart';
import '../widgets/content_width.dart';
import '../widgets/password_field.dart';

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
  final _passwordRepeat = TextEditingController();

  bool _registering = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _passwordRepeat.dispose();
    super.dispose();
  }

  void _switchMode() {
    context.read<AuthProvider>().clearError();
    _formKey.currentState!.reset();
    _password.clear();
    _passwordRepeat.clear();
    setState(() => _registering = !_registering);
  }

  /// Alanların hepsi geçerliyse isteği gönderir. Başarılı olursa ekranı
  /// değiştirmeye gerek yoktur: `app.dart` oturumu görüp ana ekranı açar.
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final auth = context.read<AuthProvider>();
    if (_registering) {
      await auth.signUp(
        name: _name.text,
        email: _email.text,
        password: _password.text,
      );
    } else {
      await auth.signIn(email: _email.text, password: _password.text);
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 24),
                  _buildForm(auth),
                  if (auth.errorMessage != null) ...[
                    const SizedBox(height: 16),
                    _buildError(context, auth.errorMessage!),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: auth.busy ? null : _submit,
                    child: auth.busy
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_registering ? 'Kayıt ol' : 'Giriş yap'),
                  ),
                  const SizedBox(height: 8),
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
    );
  }

  Widget _buildHeader(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(colors: AppTheme.weatherGradient(null, true)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.movie_filter_outlined,
            size: 40,
            color: Colors.white,
          ),
          const SizedBox(height: 12),
          Text(
            'Weatherly',
            style: text.headlineSmall?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            'Bugünün havasına ve ruh haline göre film önerileri.',
            style: text.bodyMedium?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(AuthProvider auth) {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUnfocus,
      child: Column(
        children: [
          if (_registering) ...[
            TextFormField(
              controller: _name,
              validator: Validators.name,
              maxLength: 50,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Ad',
                counterText: '',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 14),
          ],
          TextFormField(
            controller: _email,
            validator: Validators.email,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'E-posta',
              prefixIcon: Icon(Icons.mail_outline),
            ),
          ),
          const SizedBox(height: 14),
          PasswordField(
            controller: _password,
            label: 'Şifre',
            helperText: _registering
                ? 'En az 8 karakter, bir harf ve bir rakam'
                : null,
            validator: _registering
                ? Validators.newPassword
                : Validators.existingPassword,
            textInputAction: _registering
                ? TextInputAction.next
                : TextInputAction.done,
            onSubmitted: _registering ? null : _submit,
          ),
          if (_registering) ...[
            const SizedBox(height: 14),
            PasswordField(
              controller: _passwordRepeat,
              label: 'Şifre tekrarı',
              validator: (value) =>
                  Validators.passwordRepeat(value, _password.text),
              textInputAction: TextInputAction.done,
              onSubmitted: _submit,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: colors.onErrorContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: colors.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}
