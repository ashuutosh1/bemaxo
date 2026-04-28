import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../providers/auth_state.dart';

import '../../../shared/widgets/bemaxo_button.dart';
import '../../../shared/widgets/bemaxo_text_field.dart';
import '../../../shared/widgets/bemaxo_snackbar.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _fullNameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl  = TextEditingController();

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  // ✅ Validation
  String? _validate() {
    if (_fullNameCtrl.text.trim().isEmpty) {
      return 'Full name is required';
    }

    if (_usernameCtrl.text.trim().length < 3) {
      return 'Username must be at least 3 characters';
    }

    if (_usernameCtrl.text.contains(' ')) {
      return 'Username cannot contain spaces';
    }

    final usernameStatus = ref.read(authProvider).usernameStatus;

    if (usernameStatus == UsernameStatus.taken) {
      return 'Username is already taken';
    }

    if (usernameStatus == UsernameStatus.checking) {
      return 'Checking username... please wait';
    }

    if (_emailCtrl.text.trim().isEmpty) {
      return 'Email is required';
    }

    if (!_emailCtrl.text.contains('@')) {
      return 'Enter a valid email';
    }

    if (_passwordCtrl.text.length < 8) {
      return 'Password must be at least 8 characters';
    }

    if (_passwordCtrl.text != _confirmCtrl.text) {
      return 'Passwords do not match';
    }

    return null;
  }

  // ✅ Register flow
Future<void> _register() async {
  final error = _validate();

  if (error != null) {
    BemaxoSnackbar.error(context, error);
    return;
  }

  await ref.read(authProvider.notifier).register(
    email: _emailCtrl.text.trim(),
    password: _passwordCtrl.text,
    username: _usernameCtrl.text.trim(),
    fullName: _fullNameCtrl.text.trim(),
  );

  if (!mounted) return;

  /// 🔥 ALWAYS navigate (DO NOT depend on bool)
  context.go('/verify-otp', extra: {
    'email': _emailCtrl.text.trim(),
    'password': _passwordCtrl.text,
  });
}

  @override
  Widget build(BuildContext context) {
    final state   = ref.watch(authProvider);
    final loading = state.status == AuthStatus.loading;
    final usernameStatus = state.usernameStatus;
    final colors  = Theme.of(context).colorScheme;

    // 🔥 Listen for errors
    ref.listen(authProvider, (_, next) {
      if (next.error != null && mounted) {
        BemaxoSnackbar.error(context, next.error!);
        ref.read(authProvider.notifier).clearError();
      }
    });

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/login')),
        title: const Text('Create Account'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 24),

              /// ── Full Name ─────────────────────────
              BemaxoTextField(
                hint: 'Full Name',
                controller: _fullNameCtrl,
                prefixIcon: Icons.badge_outlined,
              ),
              const SizedBox(height: 16),

              /// ── Username (LIVE CHECK) ─────────────
              TextField(
                controller: _usernameCtrl,
                decoration: InputDecoration(
                  hintText: 'Username',
                  prefixIcon: const Icon(Icons.alternate_email),
                  suffixIcon: _usernameSuffix(usernameStatus),
                ),
                onChanged: (v) {
                  ref
                      .read(authProvider.notifier)
                      .onUsernameChanged(v.trim());
                  setState(() {});
                },
              ),

              if (_usernameCtrl.text.length >= 3)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _usernameHint(usernameStatus),
                  ),
                ),

              const SizedBox(height: 16),

              /// ── Email ─────────────────────────────
              BemaxoTextField(
                hint: 'Email',
                controller: _emailCtrl,
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),

              /// ── Password ──────────────────────────
              BemaxoTextField(
                hint: 'Password',
                controller: _passwordCtrl,
                prefixIcon: Icons.lock_outlined,
                isPassword: true,
              ),
              const SizedBox(height: 16),

              /// ── Confirm Password ─────────────────
              BemaxoTextField(
                hint: 'Confirm Password',
                controller: _confirmCtrl,
                prefixIcon: Icons.lock_outlined,
                isPassword: true,
              ),

              const SizedBox(height: 32),

              /// ── Register Button ──────────────────
              BemaxoButton(
                label: 'Create Account',
                isLoading: loading,
                onTap: loading ? null : _register,
              ),

              const SizedBox(height: 24),

              /// ── Login Link ───────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  GestureDetector(
                    onTap: () => context.go('/login'),
                    child: Text(
                      'Sign In',
                      style: TextStyle(
                        color: colors.primary,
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

  /// ✅ Username status icon
  Widget? _usernameSuffix(UsernameStatus status) {
    switch (status) {
      case UsernameStatus.checking:
        return const Padding(
          padding: EdgeInsets.all(14),
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      case UsernameStatus.available:
        return const Icon(Icons.check_circle, color: Colors.green);
      case UsernameStatus.taken:
        return const Icon(Icons.cancel, color: Colors.red);
      default:
        return null;
    }
  }

  /// ✅ Username hint text
  Widget _usernameHint(UsernameStatus status) {
    switch (status) {
      case UsernameStatus.checking:
        return const Text('Checking...',
            style: TextStyle(color: Colors.grey, fontSize: 12));
      case UsernameStatus.available:
        return const Text('✓ Username available',
            style: TextStyle(color: Colors.green, fontSize: 12));
      case UsernameStatus.taken:
        return const Text('✗ Username taken',
            style: TextStyle(color: Colors.red, fontSize: 12));
      default:
        return const SizedBox.shrink();
    }
  }
}