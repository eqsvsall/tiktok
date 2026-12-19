import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'history.dart';
import 'home.dart';
import 'settings.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class Shell extends StatefulWidget {
  final AppStore store;
  const Shell(this.store, {super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int page = 0;

  void go(int p) => setState(() => page = p);

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    return PopScope(
      canPop: page == 0,
      onPopInvokedWithResult: (didPop, _) { if (!didPop) go(0); },
      child: Scaffold(
        backgroundColor: C.bg,
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: Stack(children: [
            const Positioned.fill(child: DotGrid()),
            Column(children: [
              _header(context),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 380),
                  switchInCurve: Curves.easeOutCubic,
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(position: Tween(begin: const Offset(0, .04), end: Offset.zero).animate(a), child: child),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(page),
                    child: Padding(
                      // leaves room at the bottom so content can scroll clear of the floating nav bar
                      padding: EdgeInsets.only(bottom: 88 + MediaQuery.of(context).padding.bottom),
                      child: page == 0 ? HomePage(s) : page == 1 ? HistoryPage(s) : SettingsPage(s),
                    ),
                  ),
                ),
              ),
            ]),
            Positioned(
              left: 20, right: 20, bottom: MediaQuery.of(context).padding.bottom + 16,
              child: SizedBox(
                height: 64,
                child: ListenableBuilder(
                  listenable: s,
                  builder: (_, __) => LiquidGlassNavBar(
                    index: page,
                    onChanged: go,
                    icons: const [Icons.home_rounded, Icons.history_rounded, Icons.settings_rounded],
                    labels: ['Beranda', 'Riwayat (${s.items.length})', 'Pengaturan'],
                  ),
                ),
              ),
            ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideY(begin: .4, end: 0, duration: 550.ms, curve: Curves.easeOutCubic),
          ]),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) => ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.05),
              border: Border(bottom: BorderSide(color: Colors.white.withOpacity(.12), width: 1)),
            ),
            child: Row(children: [
              Pressable(
                onTap: () => go(0),
                child: Row(children: [
                  Container(
                    width: 50, height: 50, padding: const EdgeInsets.all(9),
                    decoration: neo(c: C.blue, r: 14, sh: 4),
                    child: CustomPaint(painter: TikLogoPainter(0, flat: true)),
                  ),
                  const SizedBox(width: 12),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('tiktok\ndownloader', style: ts(22, h: 1)),
                    Text('no watermark', style: ts(14, c: C.dim)),
                  ]),
                ]),
              ).animate().fadeIn(duration: 400.ms).slideX(begin: -.15, end: 0, duration: 600.ms, curve: Curves.easeOutBack),
            ]),
          ),
        ),
      );
}
