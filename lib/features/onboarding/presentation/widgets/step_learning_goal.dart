import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upskil_ai/core/theme/app_colors.dart';
import 'package:upskil_ai/core/theme/app_spacing.dart';
import 'package:upskil_ai/features/onboarding/presentation/notifiers/onboarding_notifier.dart';

class StepLearningGoal extends ConsumerWidget {
  const StepLearningGoal({super.key});

  static const _goals = [
    (id: 'get_job', label: 'Get a job', icon: Icons.work_rounded),
    (id: 'career_change', label: 'Change careers', icon: Icons.swap_horiz_rounded),
    (id: 'promotion', label: 'Get promoted', icon: Icons.trending_up_rounded),
    (id: 'freelance', label: 'Freelance / side projects', icon: Icons.laptop_rounded),
    (id: 'personal', label: 'Personal growth', icon: Icons.self_improvement_rounded),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(onboardingNotifierProvider).learningGoal;
    final notifier = ref.read(onboardingNotifierProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What\'s your main goal?',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'We\'ll focus your journey around what matters most to you.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xl),
          ..._goals.map(
            (goal) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _GoalTile(
                id: goal.id,
                label: goal.label,
                icon: goal.icon,
                isSelected: selected == goal.id,
                onTap: () => notifier.setLearningGoal(goal.id),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalTile extends StatelessWidget {
  const _GoalTile({
    required this.id,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String id;
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryBlue.withValues(alpha: 0.08)
              : Colors.white,
          border: Border.all(
            color: isSelected ? AppColors.primaryBlue : const Color(0xFFDDE0E6),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color:
                  isSelected ? AppColors.primaryBlue : AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isSelected
                          ? AppColors.primaryBlue
                          : AppColors.textPrimary,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: AppColors.primaryBlue),
          ],
        ),
      ),
    );
  }
}
