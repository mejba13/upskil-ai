import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upskil_ai/core/constants/app_routes.dart';
import 'package:upskil_ai/core/theme/app_colors.dart';
import 'package:upskil_ai/core/theme/app_spacing.dart';
import 'package:upskil_ai/features/auth/presentation/notifiers/auth_notifier.dart';
import 'package:upskil_ai/features/learn/presentation/notifiers/learn_notifier.dart';
import 'package:upskil_ai/features/lessons/domain/lesson_id.dart';

/// Skill metadata for richer UI content.
const _skillMeta = <String, ({IconData icon, String desc, int lessons})>{
  // Mobile Development
  'Flutter': (icon: Icons.phone_iphone_rounded, desc: 'Cross-platform UI toolkit', lessons: 12),
  'React Native': (icon: Icons.language_rounded, desc: 'Build native apps with JS', lessons: 10),
  'iOS (Swift)': (icon: Icons.apple_rounded, desc: 'Native Apple development', lessons: 8),
  'Android (Kotlin)': (icon: Icons.android_rounded, desc: 'Native Android apps', lessons: 9),
  'Mobile UI/UX': (icon: Icons.palette_rounded, desc: 'Design mobile interfaces', lessons: 6),
  // Web Development
  'HTML/CSS': (icon: Icons.code_rounded, desc: 'Web fundamentals', lessons: 8),
  'JavaScript': (icon: Icons.javascript_rounded, desc: 'Dynamic web programming', lessons: 14),
  'TypeScript': (icon: Icons.data_object_rounded, desc: 'Typed JavaScript', lessons: 10),
  'React': (icon: Icons.web_rounded, desc: 'Component-based UI library', lessons: 12),
  'Node.js': (icon: Icons.dns_rounded, desc: 'Server-side JavaScript', lessons: 10),
  'Next.js': (icon: Icons.rocket_launch_rounded, desc: 'Full-stack React framework', lessons: 8),
  // Data Science & AI
  'Python': (icon: Icons.terminal_rounded, desc: 'General-purpose language', lessons: 15),
  'Machine Learning': (icon: Icons.psychology_rounded, desc: 'Predictive models & algorithms', lessons: 12),
  'Deep Learning': (icon: Icons.hub_rounded, desc: 'Neural network architectures', lessons: 10),
  'Data Analysis': (icon: Icons.analytics_rounded, desc: 'Extract insights from data', lessons: 8),
  'NLP': (icon: Icons.chat_rounded, desc: 'Natural language processing', lessons: 9),
  'Computer Vision': (icon: Icons.visibility_rounded, desc: 'Image & video analysis', lessons: 8),
  // Backend Engineering
  'REST APIs': (icon: Icons.api_rounded, desc: 'API design & development', lessons: 10),
  'GraphQL': (icon: Icons.hub_rounded, desc: 'Query language for APIs', lessons: 7),
  'Databases (SQL)': (icon: Icons.storage_rounded, desc: 'Relational databases', lessons: 10),
  'Databases (NoSQL)': (icon: Icons.cloud_rounded, desc: 'Document & key-value stores', lessons: 8),
  'System Design': (icon: Icons.architecture_rounded, desc: 'Large-scale system architecture', lessons: 12),
  'Cloud (AWS/GCP)': (icon: Icons.cloud_queue_rounded, desc: 'Cloud services & deployment', lessons: 10),
  // DevOps & Cloud
  'Docker': (icon: Icons.inventory_2_rounded, desc: 'Container technology', lessons: 8),
  'Kubernetes': (icon: Icons.settings_suggest_rounded, desc: 'Container orchestration', lessons: 10),
  'CI/CD': (icon: Icons.loop_rounded, desc: 'Continuous integration & delivery', lessons: 7),
  'Terraform': (icon: Icons.construction_rounded, desc: 'Infrastructure as code', lessons: 8),
  'AWS': (icon: Icons.cloud_rounded, desc: 'Amazon Web Services', lessons: 14),
  'GCP': (icon: Icons.cloud_circle_rounded, desc: 'Google Cloud Platform', lessons: 12),
  // UI/UX Design
  'Figma': (icon: Icons.brush_rounded, desc: 'Design & prototyping tool', lessons: 10),
  'User Research': (icon: Icons.people_rounded, desc: 'Understanding user needs', lessons: 7),
  'Prototyping': (icon: Icons.widgets_rounded, desc: 'Interactive mockups', lessons: 6),
  'Design Systems': (icon: Icons.style_rounded, desc: 'Scalable design patterns', lessons: 8),
  'Accessibility': (icon: Icons.accessibility_new_rounded, desc: 'Inclusive design practices', lessons: 5),
  // Cybersecurity
  'Network Security': (icon: Icons.security_rounded, desc: 'Protect network infrastructure', lessons: 10),
  'Ethical Hacking': (icon: Icons.bug_report_rounded, desc: 'Penetration testing', lessons: 12),
  'Cryptography': (icon: Icons.lock_rounded, desc: 'Encryption & security protocols', lessons: 8),
  'Incident Response': (icon: Icons.emergency_rounded, desc: 'Security breach handling', lessons: 7),
  'OWASP': (icon: Icons.shield_rounded, desc: 'Web application security', lessons: 9),
};

const _cardColors = [
  AppColors.cardOrange,
  AppColors.cardBlue,
  AppColors.cardPurple,
  AppColors.cardPink,
  AppColors.cardGreen,
  AppColors.cardCyan,
  AppColors.cardAmber,
];

class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key});

  @override
  ConsumerState<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends ConsumerState<LearnScreen>
    with TickerProviderStateMixin {
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = ref.read(authNotifierProvider).valueOrNull?.uid;
      if (uid != null && uid.isNotEmpty) {
        ref.read(learnNotifierProvider.notifier).loadLearn(uid);
      }
    });
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(learnNotifierProvider);

    return state.when(
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      ),
      error: (message) => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48,
                  color: AppColors.textMuted),
              const SizedBox(height: AppSpacing.md),
              Text(message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary),
                  textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.md),
              TextButton(
                onPressed: () {
                  final uid =
                      ref.read(authNotifierProvider).valueOrNull?.uid;
                  if (uid != null && uid.isNotEmpty) {
                    ref.read(learnNotifierProvider.notifier).loadLearn(uid);
                  }
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      loaded: (selectedTrack, skills, completedLessonIds, experienceLevel) {
        final trackKeys = CareerSkillMap.tracks.keys.toList();
        final selectedIndex =
            trackKeys.indexOf(selectedTrack).clamp(0, trackKeys.length - 1);

        if (_tabController == null ||
            _tabController!.length != trackKeys.length) {
          _tabController?.dispose();
          _tabController = TabController(
            length: trackKeys.length,
            vsync: this,
            initialIndex: selectedIndex,
          );
        } else if (_tabController!.index != selectedIndex) {
          _tabController!.animateTo(selectedIndex);
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Learn'),
            actions: [
              IconButton(
                icon: const Icon(Icons.search_rounded),
                onPressed: () {},
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textMuted,
              indicatorColor: AppColors.primary,
              onTap: (index) {
                ref
                    .read(learnNotifierProvider.notifier)
                    .selectTrack(trackKeys[index]);
              },
              tabs: trackKeys.map((t) => Tab(text: t)).toList(),
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: trackKeys.asMap().entries.map((entry) {
              final trackIndex = entry.key;
              final track = entry.value;
              final trackSkills = CareerSkillMap.tracks[track] ?? [];
              final trackColor =
                  _cardColors[trackIndex % _cardColors.length];

              return ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding,
                  vertical: AppSpacing.md,
                ),
                itemCount: trackSkills.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, i) {
                  final skill = trackSkills[i];
                  final id = lessonId(track: track, skill: skill, index: 0);
                  final completed = completedLessonIds.contains(id);
                  final meta = _skillMeta[skill];
                  final icon = meta?.icon ?? Icons.code_rounded;
                  final desc = meta?.desc ?? 'Learn $skill';
                  final lessonCount = meta?.lessons ?? 5;

                  return Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      side: BorderSide(
                        color: completed
                            ? AppColors.success.withValues(alpha: 0.3)
                            : AppColors.borderLight,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      onTap: () {
                        context.push(
                          '/lesson/$id',
                          extra: {
                            'track': track,
                            'skill': skill,
                            'index': 0,
                            'experienceLevel': experienceLevel,
                          },
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          children: [
                            // Skill icon with track color
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: completed
                                    ? AppColors.success
                                    : trackColor,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                              ),
                              child: Icon(icon,
                                  size: 24, color: Colors.white),
                            ),
                            const SizedBox(width: AppSpacing.md),

                            // Skill info
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    skill,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    desc,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: AppColors.textMuted,
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.menu_book_rounded,
                                        size: 13,
                                        color: AppColors.textMuted,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '$lessonCount lessons',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: AppColors.textMuted,
                                              fontSize: 11,
                                            ),
                                      ),
                                      if (completed) ...[
                                        const SizedBox(width: 12),
                                        Container(
                                          padding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.success
                                                .withValues(alpha: 0.15),
                                            borderRadius:
                                                BorderRadius.circular(
                                                    AppRadius.full),
                                          ),
                                          child: Text(
                                            'Completed',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: AppColors.success,
                                                  fontSize: 10,
                                                  fontWeight:
                                                      FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // Action indicator
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: completed
                                    ? AppColors.success
                                        .withValues(alpha: 0.1)
                                    : AppColors.surfaceMuted,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                completed
                                    ? Icons.check_rounded
                                    : Icons.play_arrow_rounded,
                                color: completed
                                    ? AppColors.success
                                    : AppColors.textMuted,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
