import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upskil_ai/core/constants/app_routes.dart';
import 'package:upskil_ai/core/providers/firestore_provider.dart';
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
      final firestore = ref.read(firestoreProvider);
      await firestore
          .collection('users')
          .doc(user.uid)
          .set({
        'isOnboardingComplete': true,
        'selectedCareerTrack': onboarding.selectedCareerTrack,
        'selectedSkills': onboarding.selectedSkills,
        'experienceLevel': onboarding.experienceLevel,
        'learningGoal': onboarding.learningGoal,
      });
      await ref.read(authNotifierProvider.notifier).refreshFromFirestore();
      await ref
          .read(onboardingNotifierProvider.notifier)
          .clearSavedProgress();

      if (mounted) {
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
    final progress = (step + 1) / _totalSteps;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: step > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: notifier.previousStep,
              )
            : const SizedBox.shrink(),
        title: Text(
          'Step ${step + 1} of $_totalSteps',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
              ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: progress),
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
                builder: (_, value, __) => LinearProgressIndicator(
                  value: value,
                  minHeight: 3,
                  backgroundColor: AppColors.borderLight,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.05, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: _buildStep(step),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.sm,
            AppSpacing.screenPadding,
            AppSpacing.md,
          ),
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
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(step < _totalSteps - 1
                          ? 'Continue'
                          : 'Start Learning'),
                      const SizedBox(width: 8),
                      Icon(
                        step < _totalSteps - 1
                            ? Icons.arrow_forward_rounded
                            : Icons.rocket_launch_rounded,
                        size: 20,
                      ),
                    ],
                  ),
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
