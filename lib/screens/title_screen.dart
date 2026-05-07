import 'dart:math';
import 'package:flutter/material.dart';
import '../constants.dart';

class TitleScreen extends StatefulWidget {
  final VoidCallback onStart;
  const TitleScreen({super.key, required this.onStart});

  @override
  State<TitleScreen> createState() => _TitleScreenState();
}

class _TitleScreenState extends State<TitleScreen> with TickerProviderStateMixin {
  late final AnimationController _particleCtrl;
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _particleCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 60))..repeat();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _fadeCtrl.forward();
    });
  }

  @override
  void dispose() {
    _particleCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final features = [
      '📊 3シナリオ比較グラフ',
      '🎯 目標額から逆算',
      '📈 リアル進捗トラッカー',
      '💸 税引後資産を計算',
    ];

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          // Radial gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.4, -0.2),
                radius: 1.2,
                colors: [Color(0xFF0A1628), AppColors.bg],
              ),
            ),
          ),
          // Glow orbs
          Positioned(top: 60, left: 20,
            child: _glowOrb(320, AppColors.green, 0.12)),
          Positioned(bottom: 100, right: 20,
            child: _glowOrb(280, AppColors.pink, 0.1)),
          Positioned(top: MediaQuery.of(context).size.height * 0.4, right: 60,
            child: _glowOrb(200, AppColors.purple, 0.1)),
          // Particle canvas
          AnimatedBuilder(
            animation: _particleCtrl,
            builder: (_, __) => CustomPaint(
              painter: _ParticlePainter(_particleCtrl.value),
              child: const SizedBox.expand(),
            ),
          ),
          // Content
          FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
                  .animate(_fadeAnim),
              child: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Badge
                        Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.green.withValues(alpha: 0.12),
                            border: Border.all(color: AppColors.green.withValues(alpha: 0.3)),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('✦ 新NISA対応 2024年版 ✦',
                              style: TextStyle(fontSize: 11, color: AppColors.green,
                                  fontWeight: FontWeight.w700, letterSpacing: 0.08)),
                        ),
                        // Title
                        Text('積立',
                            style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900, height: 1.1,
                                foreground: Paint()
                                  ..shader = const LinearGradient(
                                    colors: [Color(0xFFF1F5F9), Color(0xFF94A3B8)],
                                  ).createShader(const Rect.fromLTWH(0, 0, 200, 50)))),
                        ShaderMask(
                          shaderCallback: (r) => const LinearGradient(
                            colors: [AppColors.green, AppColors.blue, AppColors.pink],
                          ).createShader(r),
                          child: const Text('シミュレーター',
                              style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900,
                                  height: 1.1, color: Colors.white)),
                        ),
                        const SizedBox(height: 16),
                        const Text('S&P500複利計算 × 税額控除対応',
                            style: TextStyle(fontSize: 13, color: AppColors.textSub, height: 1.6)),
                        const Text('NISA非課税枠 600万 ｜ 課税口座 約20.3%自動計算',
                            style: TextStyle(fontSize: 11, color: AppColors.textMute, height: 1.6)),
                        const SizedBox(height: 36),
                        // Feature chips
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: features.map((f) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              border: Border.all(color: AppColors.border),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(f, style: const TextStyle(fontSize: 12, color: AppColors.textSub)),
                          )).toList(),
                        ),
                        const SizedBox(height: 40),
                        // CTA button
                        GestureDetector(
                          onTap: widget.onStart,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.green, AppColors.blue, Color(0xFFA78BFA)],
                              ),
                              borderRadius: BorderRadius.circular(50),
                              boxShadow: [
                                BoxShadow(color: AppColors.green.withValues(alpha: 0.35), blurRadius: 40),
                                BoxShadow(color: AppColors.blue.withValues(alpha: 0.2), blurRadius: 80),
                              ],
                            ),
                            child: const Text('シミュレーション開始',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900,
                                    color: Color(0xFF04081A), letterSpacing: 0.02)),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          '※ 過去実績に基づく想定。将来の運用成果を保証するものではありません。\n税計算は概算です。実際の税額は専門家にご相談ください。',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 10, color: AppColors.textDim, height: 1.7),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glowOrb(double size, Color color, double opacity) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withValues(alpha: opacity), Colors.transparent],
        ),
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final double t;
  static final _rng = Random(42);
  static final _particles = List.generate(80, (i) => _Particle(_rng));

  _ParticlePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _particles) {
      final x = (p.x + p.vx * t * 3600) % size.width;
      final y = (p.y + p.vy * t * 3600) % size.height;
      final paint = Paint()..color = p.color.withValues(alpha: p.alpha);
      canvas.drawCircle(Offset(x, y), p.r, paint);

      for (final q in _particles) {
        final qx = (q.x + q.vx * t * 3600) % size.width;
        final qy = (q.y + q.vy * t * 3600) % size.height;
        final dx = x - qx, dy = y - qy;
        final dist = sqrt(dx * dx + dy * dy);
        if (dist < 80 && dist > 0) {
          canvas.drawLine(
            Offset(x, y), Offset(qx, qy),
            Paint()
              ..color = AppColors.blue.withValues(alpha: (1 - dist / 80) * 0.12)
              ..strokeWidth = 0.5,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.t != t;
}

class _Particle {
  final double x, y, r, vx, vy, alpha;
  final Color color;
  static const _colors = [AppColors.green, AppColors.blue, AppColors.pink, AppColors.purple, AppColors.gold];

  _Particle(Random rng)
      : x = rng.nextDouble() * 400,
        y = rng.nextDouble() * 800,
        r = rng.nextDouble() * 2 + 0.3,
        vx = (rng.nextDouble() - 0.5) * 0.4,
        vy = (rng.nextDouble() - 0.5) * 0.4,
        alpha = rng.nextDouble() * 0.7 + 0.1,
        color = _colors[rng.nextInt(5)];
}
