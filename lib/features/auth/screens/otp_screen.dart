import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../providers/auth_state.dart';
import '../../../shared/widgets/bemaxo_button.dart';
import '../../../shared/widgets/bemaxo_snackbar.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String email;
  final String password;

  const OtpScreen({
    super.key,
    required this.email,
    required this.password,
  });

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _controllers = List.generate(6, (_) => TextEditingController());
  final _focusNodes  = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _otp => _controllers.map((c) => c.text).join();

  Future<void> _verify() async {
  if (_otp.length < 6) return;

  // Step 1 — Verify OTP
  final verified = await ref.read(authProvider.notifier).verifyOtp(
    email: widget.email,
    code: _otp,
  );

  if (!verified || !mounted) return;

  // 🔥 Step 2 — SAVE PROFILE FIRST (FIX)
  await ref.read(authProvider.notifier).saveProfile();

  // Step 3 — Auto login
  final loggedIn = await ref.read(authProvider.notifier).login(
    emailOrUsername: widget.email,
    password: widget.password,
  );

  if (!mounted) return;

  if (loggedIn) {
    context.go('/feed');
  } else {
    BemaxoSnackbar.success(
      context,
      'Account verified! Please sign in.',
    );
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
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.mark_email_read_outlined,
                size: 48, color: colors.primary),
            const SizedBox(height: 16),
            Text('Verify Email',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '6-digit code sent to ${widget.email}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 40),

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
            const SizedBox(height: 32),

            // ── Verify Button ──────────────────────────
            BemaxoButton(
              label:     'Verify',
              isLoading: loading,
              onTap:     _otp.length == 6 && !loading
                  ? _verify : null,
            ),
            const SizedBox(height: 16),

            // ── Resend ─────────────────────────────────
            Center(
              child: TextButton(
                onPressed: () => ref
                    .read(authProvider.notifier)
                    .resendOtp(widget.email),
                child: const Text('Resend Code'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}