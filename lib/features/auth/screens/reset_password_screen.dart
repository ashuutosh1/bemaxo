import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../providers/auth_state.dart';
import '../../../shared/widgets/bemaxo_button.dart';
import '../../../shared/widgets/bemaxo_text_field.dart';
import '../../../shared/widgets/bemaxo_snackbar.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  final String email;
  const ResetPasswordScreen({super.key, required this.email});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState
    extends ConsumerState<ResetPasswordScreen> {
  final _controllers  = List.generate(6, (_) => TextEditingController());
  final _focusNodes   = List.generate(6, (_) => FocusNode());
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl  = TextEditingController();

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  String get _otp => _controllers.map((c) => c.text).join();

  Future<void> _reset() async {
    if (_otp.length < 6) {
      BemaxoSnackbar.error(context, 'Enter the 6-digit code');
      return;
    }
    if (_passwordCtrl.text.length < 8) {
      BemaxoSnackbar.error(
          context, 'Password must be at least 8 characters');
      return;
    }
    if (_passwordCtrl.text != _confirmCtrl.text) {
      BemaxoSnackbar.error(context, 'Passwords do not match');
      return;
    }
    final ok = await ref.read(authProvider.notifier).resetPassword(
      email:       widget.email,
      code:        _otp,
      newPassword: _passwordCtrl.text,
    );
    if (ok && mounted) {
      BemaxoSnackbar.success(context, 'Password reset! Please login.');
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authProvider).status == AuthStatus.loading;
    final colors  = Theme.of(context).colorScheme;

    ref.listen(authProvider, (_, next) {
      if (next.error != null && mounted) {
        BemaxoSnackbar.error(context, next.error!);
        ref.read(authProvider.notifier).clearError();
      }
    });

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.password_outlined,
                  size: 48, color: colors.primary),
              const SizedBox(height: 16),
              Text('Reset Password',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('Code sent to ${widget.email}',
                  style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 32),

              // ── OTP Boxes ──────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (i) =>
                  SizedBox(
                    width: 48, height: 56,
                    child: TextField(
                      controller:   _controllers[i],
                      focusNode:    _focusNodes[i],
                      maxLength:    1,
                      textAlign:    TextAlign.center,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        counterText: '',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                              color: colors.primary, width: 2),
                        ),
                      ),
                      onChanged: (val) {
                        if (val.isNotEmpty && i < 5) {
                          _focusNodes[i + 1].requestFocus();
                        } else if (val.isEmpty && i > 0) {
                          _focusNodes[i - 1].requestFocus();
                        }
                        setState(() {});
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => ref
                      .read(authProvider.notifier)
                      .forgotPassword(widget.email),
                  child: const Text('Resend Code'),
                ),
              ),
              const SizedBox(height: 16),

              BemaxoTextField(
                hint:       'New Password',
                controller: _passwordCtrl,
                prefixIcon: Icons.lock_outlined,
                isPassword: true,
              ),
              const SizedBox(height: 16),
              BemaxoTextField(
                hint:       'Confirm Password',
                controller: _confirmCtrl,
                prefixIcon: Icons.lock_outlined,
                isPassword: true,
              ),
              const SizedBox(height: 32),

              BemaxoButton(
                label:     'Reset Password',
                isLoading: loading,
                onTap:     loading ? null : _reset,
              ),
            ],
          ),
        ),
      ),
    );
  }
}