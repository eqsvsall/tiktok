import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'shell.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

// roughly where the logo sits inside the centred column (the column is taller below
// the logo than above it, so true visual centre of the logo is a bit above screen centre)
const _kLogoCenter = Alignment(0, -0.22);

class SplashScreen extends StatefulWidget {
  final AppStore store;
  const SplashScreen(this.store, {super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  // drives the circle that reveals the splash itself -- spring-driven so it eases in
  // with a liquid, slightly elastic settle rather than a flat timed curve
  late final AnimationController _reveal = AnimationController.unbounded(vsync: this);

  @override
  void initState() {
    super.initState();
    _reveal.animateWith(SpringSimulation(const SpringDescription(mass: 1, stiffness: 70, damping: 14), 0, 1, 0));
    Future.delayed(const Duration(milliseconds: 3400), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 750),
        pageBuilder: (_, __, ___) => Shell(widget.store),
        // the incoming Shell is pulled into focus through the same liquid-glass circle
        // the splash opened with, centred on the same spot
        transitionsBuilder: (_, a, __, child) => CircularReveal(
          animation: CurvedAnimation(parent: a, curve: Curves.easeOutCubic),
          center: _kLogoCenter,
          child: child,
        ),
      ));
    });
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const word = 'TikTok';
    return Scaffold(
      backgroundColor: C.bg,
      body: CircularReveal(
        animation: _reveal,
        center: _kLogoCenter,
        child: Stack(children: [
          const Positioned.fill(child: DotGrid()),
          // a soft glow that blooms behind the logo as the glass opens, reinforcing the
          // "light coming through" feeling instead of a flat colour cut
          Center(
            child: AnimatedBuilder(
              animation: _reveal,
              builder: (_, __) => Opacity(
                opacity: _reveal.value.clamp(0.0, 1.0) * .55,
                child: Container(
                  width: 260, height: 260,
                  decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [C.blue.withOpacity(.45), Colors.transparent])),
                ),
              ),
            ),
          ),
          Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              // logo: lapisan pink/mint "menghantam" keluar dengan membal
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 1300),
                curve: Curves.elasticOut,
                builder: (_, v, __) => Transform.rotate(
                  angle: (1 - v) * -.6,
                  child: Transform.scale(
                    scale: v.clamp(0.0, 1.25).toDouble(),
                    child: SizedBox(width: 150, height: 150, child: CustomPaint(painter: TikLogoPainter(v.clamp(0.0, 1.5).toDouble()))),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(mainAxisSize: MainAxisSize.min, children: [
                for (var i = 0; i < word.length; i++)
                  OutlinedText(word[i], 68)
                      .animate(delay: (650 + i * 90).ms)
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
                  .animate(delay: 1450.ms)
                  .scale(begin: Offset.zero, end: const Offset(1, 1), duration: 700.ms, curve: Curves.elasticOut)
                  .then()
                  .shake(duration: 450.ms, hz: 4, rotation: .04),
              const SizedBox(height: 46),
              const SizedBox(width: 150, child: NeoProgress())
                  .animate(delay: 1000.ms)
                  .fadeIn(duration: 400.ms)
                  .slideY(begin: .5, end: 0, duration: 500.ms, curve: Curves.easeOut),
            ]),
          ),
        ]),
      ),
    );
  }
}
