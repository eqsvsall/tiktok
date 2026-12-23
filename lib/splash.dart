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
  // drives the circle that reveals the splash itself when the screen first opens
  late final AnimationController _reveal = AnimationController(vsync: this, duration: Duration(milliseconds: 900));

  @override
  void initState() {
    super.initState();
    _reveal.forward();
    Future.delayed(Duration(milliseconds: 3000), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: Duration(milliseconds: 650),
        pageBuilder: (_, __, ___) => Shell(widget.store),
        // the incoming Shell is unmasked by a circle growing from screen centre --
        // the same circular-reveal language the splash opened with
        transitionsBuilder: (_, a, __, child) => CircularReveal(
          animation: CurvedAnimation(parent: a, curve: Curves.easeOutCubic),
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
        animation: CurvedAnimation(parent: _reveal, curve: Curves.easeOutCubic),
        child: Stack(children: [
          Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              // logo: lapisan pink/mint "menghantam" keluar dengan membal
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 1300),
                curve: Curves.elasticOut,
                builder: (_, v, __) => Transform.rotate(
                  angle: (1 - v) * -.6,
                  child: Transform.scale(
                    scale: v.clamp(0.0, 1.25).toDouble(),
                    child: SizedBox(width: 150, height: 150, child: CustomPaint(painter: TikLogoPainter(v.clamp(0.0, 1.5).toDouble()))),
                  ),
                ),
              ),
              SizedBox(height: 22),
              Text('TiktokDL', style: ts(48)).animate(delay: 600.ms).fadeIn().slideY(begin: .4, end: 0, curve: Curves.easeOutCubic),
              SizedBox(height: 46),
              SizedBox(width: 150, child: AppProgress())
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
