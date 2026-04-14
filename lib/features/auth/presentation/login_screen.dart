import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mediai/core/theme/app_colors.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mediai/core/utils/app_error_messages.dart';
import 'package:mediai/features/auth/providers/auth_provider.dart';
import 'package:mediai/shared/widgets/primary_gradient_button.dart';
import 'package:mediai/features/auth/presentation/widgets/auth_layout.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();

    if (email.isEmpty) {
      setState(() => _errorMessage = 'Veuillez saisir votre adresse email.');
      return;
    }
    if (pass.isEmpty) {
      setState(() => _errorMessage = 'Veuillez saisir votre mot de passe.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await ref.read(authProvider.notifier).loginWipe();
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: pass,
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = AppErrorMessages.getMessage(e);
          _isLoading = false;
        });
      }
    }
  }

  void _showResetPasswordDialog() {
    final resetEmailCtrl = TextEditingController(text: _emailCtrl.text.trim());
    bool isSending = false;
    String? dialogError;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Mot de passe oublié ?', style: TextStyle(color: AppColors.primary)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Entrez votre email pour recevoir un lien de réinitialisation.'),
                const SizedBox(height: 16),
                TextField(
                  controller: resetEmailCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                if (dialogError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    dialogError!,
                    style: const TextStyle(color: AppColors.error, fontSize: 13),
                  ),
                ]
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Annuler'),
              ),
              PrimaryGradientButton(
                text: 'Envoyer',
                isLoading: isSending,
                onPressed: isSending
                    ? null
                    : () async {
                        final email = resetEmailCtrl.text.trim();
                        if (email.isEmpty) {
                          setDialogState(() => dialogError = 'Veuillez saisir votre adresse email.');
                          return;
                        }
                        setDialogState(() {
                          isSending = true;
                          dialogError = null;
                        });
                        try {
                          await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
                          if (!ctx.mounted) return;
                          Navigator.of(ctx).pop();
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Un email a été envoyé.'),
                              backgroundColor: AppColors.healthy,
                            ),
                          );
                        } catch (e) {
                          setDialogState(() {
                            isSending = false;
                            if (e is FirebaseAuthException && e.code == 'user-not-found') {
                              dialogError = 'Aucun compte associé à cet email.';
                            } else {
                              dialogError = AppErrorMessages.getMessage(e);
                            }
                          });
                        }
                      },
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'MediAI Pro',
      subtitle: 'Content de vous revoir !',
      formContent: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 20),
          StatefulBuilder(
            builder: (context, setFieldState) {
              return TextField(
                controller: _passCtrl,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Mot de passe',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () => setFieldState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
              );
            },
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _showResetPasswordDialog,
              child: const Text('Mot de passe oublié ?', style: TextStyle(color: AppColors.primary)),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: const TextStyle(color: AppColors.error, fontSize: 13, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 24),
          PrimaryGradientButton(
            text: 'Se connecter',
            isLoading: _isLoading,
            onPressed: _login,
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Pas de compte ?', style: TextStyle(color: AppColors.textSecondary)),
              TextButton(
                onPressed: () => context.go('/signup'),
                child: const Text('Créer un compte', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
