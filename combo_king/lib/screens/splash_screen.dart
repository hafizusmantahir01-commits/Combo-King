import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../services/feedback.dart';
import '../theme.dart';
import '../widgets/block_painter.dart';
import '../widgets/ui.dart';
import 'home_screen.dart';

/// Animated 3D logo intro: four gem blocks tumble in, the crown drops on top,
/// sparkles pop and the title bounces in. Tap anywhere to skip.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  static const double _total = 3.0; // seconds
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3000));
  final List<Timer> _timers = [];
  bool _left = false;

  static const double s = 88; // block size
  static const double g = 8; // gap
  static const List<int> gems = [1, 3, 4, 6]; // ruby, topaz, emerald, sapphire

  @override
  void initState() {
    super.initState();
    c.forward();
    c.addStatusListener((st) {
      if (st == AnimationStatus.completed) _go();
    });
    // Little landing sounds, timed with the animation.
    for (var j = 0; j < 4; j++) {
      _timers.add(Timer(Duration(milliseconds: (150 + j * 120 + 210).round()), () => Fb.sfx('place', vol: 0.35)));
    }
    _timers.add(Timer(const Duration(milliseconds: 1050), () => Fb.sfx('king', vol: 0.4)));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage('assets/brand/crown.png'), context);
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    c.dispose();
    super.dispose();
  }

  void _go() {
    if (_left || !mounted) return;
    _left = true;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (_, __, ___) => const HomeScreen(),
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    ));
  }

  static double _iv(double t, double start, double dur) => ((t - start) / dur).clamp(0.0, 1.0);

  Matrix4 _persp() => Matrix4.identity()..setEntry(3, 2, 0.0014);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
      backgroundColor: P.bg3,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _go,
        child: GameBackground(
          child: AnimatedBuilder(
            animation: c,
            builder: (context, _) {
              final t = c.value * _total;
              return LayoutBuilder(builder: (context, cons) {
                final cx = cons.maxWidth / 2;
                final cy = cons.maxHeight * 0.42;
                return Stack(clipBehavior: Clip.none, children: [
                  // soft glow behind the logo
                  Positioned(
                    left: cx - 180,
                    top: cy - 170,
                    child: Opacity(
                      opacity: (_iv(t, 0.3, 0.9) * 0.9).clamp(0.0, 1.0),
                      child: Container(
                        width: 360,
                        height: 360,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(colors: [Color(0x8C7896FF), Color(0x007896FF)], stops: [0, 0.7]),
                        ),
                      ),
                    ),
                  ),
                  Positioned(left: cx, top: cy, child: _logo(t)),
                  _title(t, cons.maxWidth, cy),
                ]);
              });
            },
          ),
        ),
      ),
    ),
    );
  }

  /// The logo group, drawn around (0, 0), gently swaying in 3D.
  Widget _logo(double t) {
    final sway = 0.3 * sin(t * 2.0) * (t < 1.6 ? 1 : max(0.0, 1 - (t - 1.6) / 0.6));
    final children = <Widget>[];

    for (var j = 0; j < 4; j++) {
      final e = _iv(t, 0.15 + j * 0.12, 0.55);
      if (e <= 0) continue;
      final drop = Curves.bounceOut.transform(e);
      final x = (j % 2) * (s + g) - (s + g / 2);
      final y = (j ~/ 2) * (s + g) - (s + g / 2) + 60;
      children.add(Positioned(
        left: x,
        top: y - (1 - drop) * 380,
        child: Transform(
          alignment: Alignment.center,
          transform: _persp()
            ..rotateX((1 - e) * 1.0)
            ..rotateZ((1 - e) * (j.isOdd ? 0.6 : -0.6)),
          child: BlockWidget(gems[j], size: s),
        ),
      ));
    }

    final ce = _iv(t, 0.85, 0.7);
    if (ce > 0) {
      final land = Curves.elasticOut.transform(ce);
      children.add(Positioned(
        left: -105,
        // crown sits on top of the blocks, not over them
        top: -(s + g / 2) + 60 - 148 - (1 - land) * 260,
        child: Transform.rotate(
          angle: (1 - ce) * -0.3,
          child: Transform.scale(
            scale: 0.5 + 0.5 * land,
            child: Image.asset('assets/brand/crown.png', width: 210, filterQuality: FilterQuality.medium),
          ),
        ),
      ));
    }

    const sparks = [Offset(-122, 10), Offset(128, -70), Offset(114, 138)];
    for (var i = 0; i < sparks.length; i++) {
      final e = _iv(t, 1.55 + i * 0.15, 0.5);
      if (e <= 0) continue;
      final sc = Curves.elasticOut.transform(e) * (0.8 + 0.2 * sin(t * 6 + i));
      children.add(Positioned(
        left: sparks[i].dx - 15,
        top: sparks[i].dy - 15,
        child: Transform.scale(scale: max(0.0, sc), child: const CustomPaint(size: Size(30, 30), painter: _Sparkle())),
      ));
    }

    return Transform(
      alignment: Alignment.center,
      transform: _persp()..rotateY(sway),
      child: SizedBox(width: 0, height: 0, child: Stack(clipBehavior: Clip.none, children: children)),
    );
  }

  Widget _title(double t, double width, double cy) {
    final te = _iv(t, 1.6, 0.6);
    final ta = _iv(t, 2.0, 0.3);
    return Positioned(
      left: 0,
      right: 0,
      top: cy + 176,
      child: Column(children: [
        Opacity(
          opacity: min(1.0, te * 3),
          child: Transform.scale(
            scale: 0.3 + 0.7 * Curves.elasticOut.transform(te),
            child: SizedBox(
              width: min(width - 40, 360),
              child: const FittedBox(fit: BoxFit.scaleDown, child: Word3D('COMBO KING', size: 52)),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Opacity(opacity: ta, child: Text('Build combos. Rule the board.', style: nun(17, color: P.soft))),
      ]),
    );
  }
}

class _Sparkle extends CustomPainter {
  const _Sparkle();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final p = Path()
      ..moveTo(r, 0)
      ..lineTo(r * 1.25, r * 0.75)
      ..lineTo(r * 2, r)
      ..lineTo(r * 1.25, r * 1.25)
      ..lineTo(r, r * 2)
      ..lineTo(r * 0.75, r * 1.25)
      ..lineTo(0, r)
      ..lineTo(r * 0.75, r * 0.75)
      ..close();
    canvas.drawPath(p, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
