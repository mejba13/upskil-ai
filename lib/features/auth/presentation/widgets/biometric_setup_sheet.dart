import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upskil_ai/core/theme/app_colors.dart';
import 'package:upskil_ai/core/theme/app_spacing.dart';

const _kBiometricEnabledKey = 'biometric_enabled';

Future<void> showBiometricSetupSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _BiometricSetupSheet(),
  );
}

class _BiometricSetupSheet extends StatefulWidget {
  const _BiometricSetupSheet();

  @override
  State<_BiometricSetupSheet> createState() => _BiometricSetupSheetState();
}

class _BiometricSetupSheetState extends State<_BiometricSetupSheet> {
  final _auth = LocalAuthentication();
  bool _checking = false;

  Future<void> _enable() async {
    setState(() => _checking = true);
    try {
      final available = await _auth.isDeviceSupported();
      if (!available) {
        _showSnack('Biometrics not available on this device');
        return;
      }
      final enrolled = await _auth.getAvailableBiometrics();
      if (enrolled.isEmpty) {
        _showSnack('No biometrics enrolled. Please add one in Settings.');
        return;
      }
      final authenticated = await _auth.authenticate(
        localizedReason: 'Enable biometric sign-in for Upskil AI',
        options: const AuthenticationOptions(biometricOnly: true),
      );
      if (authenticated) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_kBiometricEnabledKey, true);
        if (mounted) Navigator.of(context).pop();
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textSecondary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Icon(Icons.fingerprint, size: 56, color: AppColors.primaryBlue),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Enable Biometric Sign-In',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Use Face ID or fingerprint to sign in faster next time.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton(
            onPressed: _checking ? null : _enable,
            child: _checking
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Enable Biometrics'),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Skip for now'),
          ),
        ],
      ),
    );
  }
}
