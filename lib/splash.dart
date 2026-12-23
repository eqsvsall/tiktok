import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'shell.dart';
import 'store.dart';
import 'theme.dart';

class SplashScreen extends StatefulWidget {
  final AppStore store;
  const SplashScreen(this.store, {super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => Shell(widget.store),
          transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
          transitionDuration: const Duration(milliseconds: 450),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      backgroundColor: c.bg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [c.primary, c.primary.withValues(alpha: 0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: c.primary.withValues(alpha: 0.4),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: const Icon(Icons.download_rounded, color: Colors.white, size: 42),
            )
                .animate()
                .scale(begin: const Offset(0.6, 0.6), duration: 600.ms, curve: Curves.easeOutBack)
                .fadeIn(duration: 400.ms),
            const SizedBox(height: 24),
            Text(
              'TiktokDL',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: c.ink,
                letterSpacing: -0.5,
              ),
            )
                .animate(delay: 200.ms)
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.3, end: 0, duration: 500.ms, curve: Curves.easeOutCubic),
            const SizedBox(height: 8),
            Text(
              'Download tanpa watermark',
              style: TextStyle(fontSize: 14, color: c.muted, fontWeight: FontWeight.w500),
            ).animate(delay: 400.ms).fadeIn(duration: 400.ms),
            const SizedBox(height: 40),
            SizedBox(
              width: 120,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  minHeight: 4,
                  backgroundColor: c.surface2,
                  color: c.primary,
                ),
              ),
            ).animate(delay: 500.ms).fadeIn(duration: 300.ms),
          ],
        ),
      ),
    );
  }
}
