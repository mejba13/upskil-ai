import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upskil_ai/core/constants/app_routes.dart';
import 'package:upskil_ai/core/theme/app_colors.dart';
import 'package:upskil_ai/core/theme/app_spacing.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/features/auth/presentation/widgets/biometric_setup_sheet.dart';
import 'package:upskil_ai/features/onboarding/presentation/notifiers/onboarding_notifier.dart';
import 'package:upskil_ai/features/onboarding/presentation/widgets/step_career_track.dart';
import 'package:upskil_ai/features/onboarding/presentation/widgets/step_experience_level.dart';
import 'package:upskil_ai/features/onboarding/presentation/widgets/step_learning_goal.dart';
import 'package:upskil_ai/features/onboarding/presentation/widgets/step_skills.dart';

class AssessmentScreen extends ConsumerStatefulWidget {
  const AssessmentScreen({super.key});

  @override
  ConsumerState<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends ConsumerState<AssessmentScreen> {
  bool _saving = false;

  Future<void> _complete() async {
    final onboarding = ref.read(onboardingNotifierProvider);
    final authState = ref.read(authNotifierProvider);
    final user = authState.valueOrNull;
    if (user == null) return;

    setState(() => _saving = true);
    try {
      // Write to Firestore
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'isOnboardingComplete': true,
        'selectedCareerTrack': onboarding.selectedCareerTrack,
        'selectedSkills': onboarding.selectedSkills,
        'experienceLevel': onboarding.experienceLevel,
        'learningGoal': onboarding.learningGoal,
      });
      // Manually refresh auth state so GoRouter redirects to /home
      await ref.read(authNotifierProvider.notifier).refreshFromFirestore();
      // Clear persisted wizard progress
      await ref.read(onboardingNotifierProvider.notifier).clearSavedProgress();

      if (mounted) {
        // Offer biometric setup before navigating
        await showBiometricSetupSheet(context);
        if (mounted) context.go(AppRoutes.home);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  static const _totalSteps = 4;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingNotifierProvider);
    final step = state.currentStep;
    final notifier = ref.read(onboardingNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        leading: step > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: notifier.previousStep,
              )
            : null,
        title: Text('Step ${step + 1} of $_totalSteps'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: (step + 1) / _totalSteps,
            backgroundColor: AppColors.surfaceLight,
            color: AppColors.primaryBlue,
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _buildStep(step),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ElevatedButton(
            onPressed: _canAdvance(state, step)
                ? () {
                    if (step < _totalSteps - 1) {
                      notifier.nextStep();
                    } else {
                      _complete();
                    }
                  }
                : null,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(step < _totalSteps - 1 ? 'Continue' : 'Start Learning'),
          ),
        ),
      ),
    );
  }

  bool _canAdvance(state, int step) {
    return switch (step) {
      0 => state.selectedCareerTrack != null,
      1 => state.selectedSkills.isNotEmpty,
      2 => state.experienceLevel != null,
      3 => state.learningGoal != null,
      _ => false,
    };
  }

  Widget _buildStep(int step) {
    return switch (step) {
      0 => const StepCareerTrack(key: ValueKey(0)),
      1 => const StepSkills(key: ValueKey(1)),
      2 => const StepExperienceLevel(key: ValueKey(2)),
      3 => const StepLearningGoal(key: ValueKey(3)),
      _ => const SizedBox.shrink(),
    };
  }
}
