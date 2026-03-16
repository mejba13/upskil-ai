import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upskil_ai/core/theme/app_colors.dart';
import 'package:upskil_ai/core/theme/app_spacing.dart';
import 'package:upskil_ai/core/widgets/animated_entrance.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/features/profile/presentation/notifiers/profile_notifier.dart';
import 'package:upskil_ai/features/profile/presentation/notifiers/profile_state.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = ref.read(authNotifierProvider).valueOrNull?.uid;
      if (uid != null && uid.isNotEmpty) {
        ref.read(profileNotifierProvider.notifier).loadProfile(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileNotifierProvider);

    // Show errors via SnackBar
    ref.listen<ProfileState>(profileNotifierProvider, (prev, next) {
      if (next is ProfileStateError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.message)),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: switch (state) {
        ProfileStateLoading() || ProfileStateSaving() =>
          const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        ProfileStateError(:final message) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                TextButton(
                  onPressed: () {
                    final uid =
                        ref.read(authNotifierProvider).valueOrNull?.uid;
                    if (uid != null && uid.isNotEmpty) {
                      ref
                          .read(profileNotifierProvider.notifier)
                          .loadProfile(uid);
                    }
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ProfileStateLoaded(
          :final displayName,
          :final email,
          :final xp,
          :final streakDays,
          :final completedLessons,
          :final experienceLevel,
          :final notificationsEnabled,
        ) =>
          _ProfileContent(
            displayName: displayName,
            email: email,
            xp: xp,
            streakDays: streakDays,
            completedLessons: completedLessons,
            experienceLevel: experienceLevel,
            notificationsEnabled: notificationsEnabled,
          ),
      },
    );
  }
}

class _ProfileContent extends ConsumerWidget {
  const _ProfileContent({
    required this.displayName,
    required this.email,
    required this.xp,
    required this.streakDays,
    required this.completedLessons,
    required this.experienceLevel,
    required this.notificationsEnabled,
  });

  final String displayName;
  final String email;
  final int xp;
  final int streakDays;
  final int completedLessons;
  final String experienceLevel;
  final bool notificationsEnabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.read(authNotifierProvider).valueOrNull?.uid ?? '';

    return Column(
      children: [
        // ── Section 1: Profile Header (dark hero, outside scroll) ──
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
          ),
          child: Column(
            children: [
              // Profile image with white border
              Container(
                width: 106,
                height: 106,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: ClipOval(
                  child: Image.network(
                    'https://randomuser.me/api/portraits/men/32.jpg',
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 100,
                      height: 100,
                      decoration: const BoxDecoration(
                        gradient: AppColors.purpleGradient,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        displayName.isNotEmpty
                            ? displayName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                displayName,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                email,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white54,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              // Stats row
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _HeroStat(value: '$xp', label: 'XP'),
                    Container(width: 1, height: 32, color: Colors.white24),
                    _HeroStat(value: '$streakDays', label: 'Day Streak'),
                    Container(width: 1, height: 32, color: Colors.white24),
                    _HeroStat(value: '$completedLessons', label: 'Lessons'),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── Scrollable content below header ──
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
            ),
            child: Column(
              children: AnimatedEntrance.staggered(
                children: [
                  // ── Section 2: Achievements ──
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Achievements',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _AchievementBadge(
                                title: 'First Lesson',
                                subtitle: 'Completed your first lesson',
                                icon: Icons.lightbulb_rounded,
                                color: AppColors.cardOrange,
                              ),
                              const SizedBox(width: 8),
                              _AchievementBadge(
                                title: 'Week Warrior',
                                subtitle: '7-day learning streak',
                                icon: Icons.local_fire_department,
                                color: AppColors.cardPurple,
                              ),
                              const SizedBox(width: 8),
                              _AchievementBadge(
                                title: 'Quick Learner',
                                subtitle: 'Finished 5 lessons',
                                icon: Icons.speed_rounded,
                                color: AppColors.cardBlue,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Section 3: Settings Card ──
                  Card(
                    elevation: 0,
                    color: AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Settings',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              const Icon(
                                Icons.trending_up_rounded,
                                size: 18,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              const Text('Experience Level'),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(
                                  value: 'beginner', label: Text('Beginner')),
                              ButtonSegment(
                                  value: 'intermediate',
                                  label: Text('Intermediate')),
                              ButtonSegment(
                                  value: 'advanced', label: Text('Advanced')),
                            ],
                            selected: {experienceLevel},
                            onSelectionChanged: (selected) {
                              ref
                                  .read(profileNotifierProvider.notifier)
                                  .updateExperienceLevel(uid, selected.first);
                            },
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Daily Reminders'),
                            value: notificationsEnabled,
                            onChanged: (enabled) {
                              ref
                                  .read(profileNotifierProvider.notifier)
                                  .toggleNotifications(enabled);
                            },
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Dark Mode'),
                            value: false,
                            onChanged: (_) {},
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Section 4: Account Card ──
                  Card(
                    elevation: 0,
                    color: AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            AppSpacing.md,
                            AppSpacing.md,
                            AppSpacing.sm,
                          ),
                          child: Text(
                            'Account',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ),
                        ListTile(
                          leading: const Icon(Icons.person_outline),
                          title: const Text('Edit Profile'),
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: AppColors.textMuted,
                          ),
                          onTap: () {},
                        ),
                        ListTile(
                          leading: const Icon(Icons.email_outlined),
                          title: const Text('Change Email'),
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: AppColors.textMuted,
                          ),
                          onTap: () =>
                              _showChangeEmailDialog(context, ref, uid),
                        ),
                        ListTile(
                          leading: const Icon(Icons.lock_outline),
                          title: const Text('Change Password'),
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: AppColors.textMuted,
                          ),
                          onTap: () =>
                              _showChangePasswordDialog(context, ref, uid),
                        ),
                        ListTile(
                          leading: const Icon(Icons.help_outline),
                          title: const Text('Help & Support'),
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: AppColors.textMuted,
                          ),
                          onTap: () {},
                        ),
                        ListTile(
                          leading: const Icon(Icons.shield_outlined),
                          title: const Text('Privacy Policy'),
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: AppColors.textMuted,
                          ),
                          onTap: () {},
                        ),
                        const Divider(height: 1, color: AppColors.borderLight),
                        ListTile(
                          leading:
                              const Icon(Icons.logout, color: AppColors.error),
                          title: const Text(
                            'Sign Out',
                            style: TextStyle(color: AppColors.error),
                          ),
                          onTap: () {
                            ref
                                .read(profileNotifierProvider.notifier)
                                .signOut();
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.delete_forever,
                              color: AppColors.error),
                          title: const Text(
                            'Delete Account',
                            style: TextStyle(color: AppColors.error),
                          ),
                          onTap: () =>
                              _showDeleteAccountDialog(context, ref, uid),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Section 5: App Version Footer ──
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Center(
                      child: Text(
                        'Upskil AI v1.0.0',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                            ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showChangeEmailDialog(
      BuildContext context, WidgetRef ref, String uid) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Email'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'New Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            TextField(
              controller: passwordController,
              decoration:
                  const InputDecoration(labelText: 'Current Password'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(profileNotifierProvider.notifier).changeEmail(
                    uid,
                    emailController.text.trim(),
                    passwordController.text,
                  );
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(
      BuildContext context, WidgetRef ref, String uid) {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentController,
              decoration:
                  const InputDecoration(labelText: 'Current Password'),
              obscureText: true,
            ),
            TextField(
              controller: newController,
              decoration:
                  const InputDecoration(labelText: 'New Password'),
              obscureText: true,
            ),
            TextField(
              controller: confirmController,
              decoration: const InputDecoration(
                  labelText: 'Confirm New Password'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (newController.text != confirmController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Passwords do not match.')),
                );
                return;
              }
              Navigator.pop(ctx);
              ref
                  .read(profileNotifierProvider.notifier)
                  .changePassword(
                    uid,
                    currentController.text,
                    newController.text,
                  );
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(
      BuildContext context, WidgetRef ref, String uid) {
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'This action is permanent and cannot be undone. All your data will be deleted.',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              decoration:
                  const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error),
            onPressed: () {
              Navigator.pop(ctx);
              ref
                  .read(profileNotifierProvider.notifier)
                  .deleteAccount(uid, passwordController.text);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white54,
              ),
        ),
      ],
    );
  }
}

class _AchievementBadge extends StatelessWidget {
  const _AchievementBadge({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
