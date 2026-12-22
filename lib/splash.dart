import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'shell.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class SplashScreen extends StatefulWidget {
  final AppStore store;
  const SplashScreen(this.store, {super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  // 0 -> 1: traces the logo's outline ("the logo draws itself")
  late final AnimationController _draw = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  // 0 -> 1, started a little before _draw finishes: crossfades the outline into the
  // full coloured logo while it scales up from .82 to 1
  late final AnimationController _fill = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  @override
  void initState() {
    super.initState();
    _draw.forward();
    Future.delayed(const Duration(milliseconds: 750), () { if (mounted) _fill.forward(); });
    Future.delayed(const Duration(milliseconds: 3600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (_, __, ___) => Shell(widget.store),
        // plain scale + fade -- no circular mask this time
        transitionsBuilder: (_, a, __, child) {
          final curved = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(scale: Tween(begin: .96, end: 1.0).animate(curved), child: child),
          );
        },
      ));
    });
  }

  @override
  void dispose() {
    _draw.dispose();
    _fill.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const word = 'TikTok';
    return Scaffold(
      backgroundColor: C.bg,
      body: Stack(children: [
        const Positioned.fill(child: DotGrid()),
        Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: 150, height: 150,
              child: AnimatedBuilder(
                animation: Listenable.merge([_draw, _fill]),
                builder: (_, __) {
                  final f = _fill.value.clamp(0.0, 1.0);
                  return Stack(alignment: Alignment.center, children: [
                    // the stroke outline fades out as the full logo fades in
                    Opacity(
                      opacity: 1 - f,
                      child: CustomPaint(painter: TikLogoDrawPainter(_draw.value, color: C.ink)),
                    ),
                    Opacity(
                      opacity: f,
                      child: Transform.scale(
                        scale: .82 + .18 * Curves.easeOutBack.transform(f),
                        child: CustomPaint(painter: TikLogoPainter(f)),
                      ),
                    ),
                  ]);
                },
              ),
            ),
            const SizedBox(height: 22),
            Row(mainAxisSize: MainAxisSize.min, children: [
              for (var i = 0; i < word.length; i++)
                OutlinedText(word[i], 68)
                    .animate(delay: (900 + i * 90).ms)
                    .fadeIn(duration: 250.ms)
                    .slideY(begin: .7, end: 0, duration: 520.ms, curve: Curves.easeOutBack),
            ]),
            const SizedBox(height: 16),
            Transform.rotate(
              angle: -.04,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                decoration: neo(c: C.blue, r: 12, sh: 5),
                child: Text('Download', style: ts(34)),
              ),
            )
                .animate(delay: 1750.ms)
                .scale(begin: Offset.zero, end: const Offset(1, 1), duration: 600.ms, curve: Curves.easeOutBack)
                .then()
                .shake(duration: 400.ms, hz: 4, rotation: .03),
            const SizedBox(height: 46),
            const SizedBox(width: 150, child: NeoProgress())
                .animate(delay: 1400.ms)
                .fadeIn(duration: 400.ms)
                .slideY(begin: .5, end: 0, duration: 500.ms, curve: Curves.easeOut),
          ]),
        ),
      ]).animate().fadeIn(duration: 400.ms),
    );
  }
}
