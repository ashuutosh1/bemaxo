import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../providers/auth_state.dart';
import '../../../shared/widgets/bemaxo_button.dart';
import '../../../shared/widgets/bemaxo_text_field.dart';
import '../../../shared/widgets/bemaxo_snackbar.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _loginCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _loginCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_loginCtrl.text.trim().isEmpty ||
        _passwordCtrl.text.isEmpty) {
      BemaxoSnackbar.error(context, 'Please fill in all fields');
      return;
    }
    final ok = await ref.read(authProvider.notifier).login(
      emailOrUsername: _loginCtrl.text.trim(),
      password:        _passwordCtrl.text,
    );
    if (ok && mounted) context.go('/feed');
  }

  @override
  Widget build(BuildContext context) {
    final state   = ref.watch(authProvider);
    final loading = state.status == AuthStatus.loading;
    final colors  = Theme.of(context).colorScheme;

    ref.listen(authProvider, (_, next) {
      if (next.error != null && mounted) {
        BemaxoSnackbar.error(context, next.error!);
        ref.read(authProvider.notifier).clearError();
      }
    });

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 60),

              // ── Logo ──────────────────────────────────
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colors.primary, colors.secondary],
                    begin:  Alignment.topLeft,
                    end:    Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.camera_alt_outlined,
                    color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              Text('Bemaxo',
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(
                  fontWeight: FontWeight.bold,
                  color:      colors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text('Sign in to continue',
                  style: TextStyle(color: Colors.grey[500])),
              const SizedBox(height: 48),

              // ── Fields ────────────────────────────────
              BemaxoTextField(
                hint:       'Email or Username',
                controller: _loginCtrl,
                prefixIcon: Icons.person_outline,
              ),
              const SizedBox(height: 16),
              BemaxoTextField(
                hint:       'Password',
                controller: _passwordCtrl,
                prefixIcon: Icons.lock_outlined,
                isPassword: true,
              ),
              const SizedBox(height: 8),

              // ── Forgot Password ───────────────────────
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => context.push('/forgot-password'),
                  child: const Text('Forgot Password?'),
                ),
              ),
              const SizedBox(height: 16),

              // ── Login Button ──────────────────────────
              BemaxoButton(
                label:     'Sign In',
                isLoading: loading,
                onTap:     loading ? null : _login,
              ),
              const SizedBox(height: 32),

              // ── Divider ───────────────────────────────
              Row(children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('OR',
                      style: TextStyle(color: Colors.grey[500])),
                ),
                const Expanded(child: Divider()),
              ]),
              const SizedBox(height: 32),

              // ── Register Link ─────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Don't have an account? ",
                      style: TextStyle(color: Colors.grey[600])),
                  GestureDetector(
                    onTap: () => context.go('/register'),
                    child: Text('Sign Up',
                      style: TextStyle(
                        color:      colors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}