import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:upskil_ai/core/constants/app_routes.dart';
import 'package:upskil_ai/core/theme/app_colors.dart';
import 'package:upskil_ai/core/widgets/upskil_logo.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  // Master animation controller (3 seconds total)
  late final AnimationController _master;

  // Phase 1: Logo mark entrance (0% – 35%)
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _glowOpacity;

  // Phase 2: Shimmer sweep across logo (25% – 55%)
  late final Animation<double> _shimmerProgress;

  // Phase 3: Wordmark + tagline (40% – 70%)
  late final Animation<double> _wordmarkOpacity;
  late final Animation<Offset> _wordmarkSlide;
  late final Animation<double> _taglineOpacity;
  late final Animation<Offset> _taglineSlide;

  // Phase 4: Subtle pulse on the glow (60% – 100%)
  late final Animation<double> _glowPulse;

  // Background particles controller
  late final AnimationController _particleCtrl;

  @override
  void initState() {
    super.initState();

    // Immersive status bar
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    // ── Master timeline: 3 seconds ──
    _master = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    // Phase 1: Logo entrance
    _logoScale = Tween(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _master,
        curve: const Interval(0.0, 0.35, curve: Curves.elasticOut),
      ),
    );
    _logoOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _master,
        curve: const Interval(0.0, 0.2, curve: Curves.easeOut),
      ),
    );
    _glowOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _master,
        curve: const Interval(0.1, 0.4, curve: Curves.easeOut),
      ),
    );

    // Phase 2: Shimmer sweep
    _shimmerProgress = Tween(begin: -0.5, end: 1.5).animate(
      CurvedAnimation(
        parent: _master,
        curve: const Interval(0.25, 0.55, curve: Curves.easeInOut),
      ),
    );

    // Phase 3: Wordmark
    _wordmarkOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _master,
        curve: const Interval(0.4, 0.6, curve: Curves.easeOut),
      ),
    );
    _wordmarkSlide = Tween(
      begin: const Offset(0, 12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _master,
        curve: const Interval(0.4, 0.6, curve: Curves.easeOutCubic),
      ),
    );

    // Tagline (slightly delayed)
    _taglineOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _master,
        curve: const Interval(0.5, 0.7, curve: Curves.easeOut),
      ),
    );
    _taglineSlide = Tween(
      begin: const Offset(0, 10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _master,
        curve: const Interval(0.5, 0.7, curve: Curves.easeOutCubic),
      ),
    );

    // Phase 4: Glow pulse
    _glowPulse = Tween(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(
        parent: _master,
        curve: const Interval(0.6, 1.0, curve: Curves.easeInOut),
      ),
    );

    // Particle drift (continuous loop)
    _particleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _master.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future<void>.delayed(const Duration(milliseconds: 3200));
    if (!mounted) return;
    context.go(AppRoutes.welcome);
  }

  @override
  void dispose() {
    _master.dispose();
    _particleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: AnimatedBuilder(
        animation: Listenable.merge([_master, _particleCtrl]),
        builder: (context, _) {
          return Stack(
            fit: StackFit.expand,
            children: [
              // ── Layer 1: Background gradient ──
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF06060F),
                      Color(0xFF0D0D1F),
                      Color(0xFF141428),
                      Color(0xFF0D0D1F),
                    ],
                    stops: [0.0, 0.3, 0.7, 1.0],
                  ),
                ),
              ),

              // ── Layer 2: Floating particles ──
              CustomPaint(
                size: size,
                painter: _ParticlePainter(
                  progress: _particleCtrl.value,
                  opacity: _logoOpacity.value,
                ),
              ),

              // ── Layer 3: Radial glow behind logo ──
              Center(
                child: Opacity(
                  opacity: _glowOpacity.value,
                  child: Transform.scale(
                    scale: _glowPulse.value,
                    child: Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.primary.withValues(alpha: 0.2),
                            AppColors.primary.withValues(alpha: 0.06),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // ── Layer 4: Secondary accent glow ──
              Center(
                child: Opacity(
                  opacity: _glowOpacity.value * 0.6,
                  child: Transform.translate(
                    offset: const Offset(0, 60),
                    child: Container(
                      width: 160,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: RadialGradient(
                          colors: [
                            AppColors.secondary.withValues(alpha: 0.15),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // ── Layer 5: Logo + Text ──
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo mark with shimmer
                    Opacity(
                      opacity: _logoOpacity.value,
                      child: Transform.scale(
                        scale: _logoScale.value,
                        child: SizedBox(
                          width: 120,
                          height: 120,
                          child: ShaderMask(
                            shaderCallback: (bounds) {
                              final sweepX = _shimmerProgress.value;
                              return LinearGradient(
                                begin: Alignment(sweepX - 0.4, -0.5),
                                end: Alignment(sweepX + 0.4, 0.5),
                                colors: const [
                                  Colors.white,
                                  Color(0xDDFFFFFF),
                                  Color(0xFFFFFFFF),
                                ],
                                stops: const [0.0, 0.5, 1.0],
                              ).createShader(bounds);
                            },
                            blendMode: BlendMode.srcIn,
                            child: const UpSkilLogoMark(
                              size: 120,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),

                    // Wordmark "UPSKIL"
                    Transform.translate(
                      offset: _wordmarkSlide.value,
                      child: Opacity(
                        opacity: _wordmarkOpacity.value,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              'UPSKIL',
                              style: GoogleFonts.outfit(
                                fontSize: 38,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 5.0,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF8B7FF0),
                                    Color(0xFF6B5CE7),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'AI',
                                style: GoogleFonts.outfit(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 1.0,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Tagline
                    Transform.translate(
                      offset: _taglineSlide.value,
                      child: Opacity(
                        opacity: _taglineOpacity.value,
                        child: Text(
                          'Upskill Yourself, One Lesson at a Time',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: Colors.white54,
                            letterSpacing: 0.8,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Layer 6: Bottom "Powered by" text ──
              Positioned(
                bottom: 48,
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: _taglineOpacity.value * 0.5,
                  child: Text(
                    'Powered by AI',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Colors.white30,
                      letterSpacing: 2.0,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── Floating particles painter ──
class _ParticlePainter extends CustomPainter {
  _ParticlePainter({required this.progress, required this.opacity});

  final double progress;
  final double opacity;

  // Deterministic "random" particles seeded from index
  static const int _count = 30;

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity < 0.01) return;

    final rng = math.Random(42);

    for (int i = 0; i < _count; i++) {
      final baseX = rng.nextDouble() * size.width;
      final baseY = rng.nextDouble() * size.height;
      final radius = 1.0 + rng.nextDouble() * 2.0;
      final speed = 0.3 + rng.nextDouble() * 0.7;
      final phase = rng.nextDouble() * math.pi * 2;

      // Gentle floating motion
      final dx = math.sin(progress * math.pi * 2 * speed + phase) * 15;
      final dy = math.cos(progress * math.pi * 2 * speed * 0.7 + phase) * 10;

      final particleOpacity =
          (0.15 + rng.nextDouble() * 0.25) * opacity;

      final paint = Paint()
        ..color = (i % 2 == 0 ? AppColors.primary : AppColors.secondary)
            .withValues(alpha: particleOpacity)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(baseX + dx, baseY + dy),
        radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.opacity != opacity;
}
