import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/primary_button.dart';

/// Password reset has no backend endpoint yet (not in the Phase 1 API
/// surface). This screen is real UI, not a fake success message: submitting
/// shows an honest "not available yet" state instead of pretending to work.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _showUnavailableNotice = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const BackButton()),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reset your password',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  "Enter your account email and we'll send reset instructions.",
                  style: TextStyle(color: AppColors.secondaryText),
                ),
                const SizedBox(height: AppSpacing.xl),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: (value) {
                    if (value == null || !value.contains('@')) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: 'Send reset link',
                  onPressed: () {
                    if (!_formKey.currentState!.validate()) return;
                    setState(() => _showUnavailableNotice = true);
                  },
                ),
                if (_showUnavailableNotice) ...[
                  const SizedBox(height: AppSpacing.lg),
                  const Text(
                    'Password reset isn\'t available yet. Please contact support '
                    'to regain access to your account.',
                    style: TextStyle(color: AppColors.warning),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
