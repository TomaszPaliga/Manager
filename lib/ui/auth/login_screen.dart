import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../settings/language_switch.dart';
import 'auth_view_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // validate() runs the validators on both fields
  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthViewModel>().login(
        _usernameController.text.trim(),
        _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthViewModel>().state;
    final inProgress = state is AuthInProgress;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Language can be changed before logging in
            const Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.all(8),
                child: LanguageSwitch(),
              ),
            ),
            Expanded(
              child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(30),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.welcome,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 207, 0, 155),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  TextFormField(
                    controller: _usernameController,
                    decoration: InputDecoration(labelText: l10n.username),
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      final isEmpty = value == null || value.trim().isEmpty;
                      return isEmpty ? l10n.enterUsername : null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    decoration: InputDecoration(labelText: l10n.password),
                    obscureText: true, // Hides the password
                    onFieldSubmitted: (_) => _submit(),
                    validator: (value) {
                      final isEmpty = value == null || value.isEmpty;
                      return isEmpty ? l10n.enterPassword : null;
                    },
                  ),
                  const SizedBox(height: 24),
                  // Only there after a failed login
                  if (state case AuthError(:final reason))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        switch (reason) {
                          AuthFailure.wrongCredentials =>
                            l10n.errorWrongCredentials,
                          AuthFailure.serverUnreachable =>
                            l10n.errorServerUnreachable,
                          AuthFailure.sessionExpired => l10n.errorSessionExpired,
                          AuthFailure.other => l10n.errorLoginFailed,
                        },
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  FilledButton(
                    // null disables the button so you can't log in twice
                    onPressed: inProgress ? null : _submit,
                    child: inProgress
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.logIn),
                  ),
                  const SizedBox(height: 16),
                  Text(l10n.demoAccount, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
            ),
          ],
        ),
      ),
    );
  }
}
