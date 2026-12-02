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
  bool menu = false;

  void go(int p) => setState(() { page = p; menu = false; });

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    return PopScope(
      canPop: page == 0 && !menu,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (menu) { setState(() => menu = false); } else { go(0); }
      },
      child: Scaffold(
        backgroundColor: C.bg,
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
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
                    child: page == 0 ? HomePage(s) : page == 1 ? HistoryPage(s) : SettingsPage(s),
                  ),
                ),
              ),
            ]),
            if (menu) Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.translucent, onTap: () => setState(() => menu = false))),
            if (menu) Positioned(top: MediaQuery.of(context).padding.top + 84, right: 16, child: _menu()),
          ]),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) => Container(
        padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, 12),
        decoration: const BoxDecoration(color: Color(0xFFFFFAF0), border: Border(bottom: BorderSide(color: C.ink, width: 3))),
        child: Row(children: [
          Pressable(
            onTap: () => go(0),
            child: Row(children: [
              Container(
                width: 52, height: 52, padding: const EdgeInsets.all(9), decoration: neo(c: C.yellow, r: 14, sh: 4),
                child: CustomPaint(painter: TikLogoPainter(0, flat: true)),
              ),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('tiktok\ndownloader', style: ts(22, h: 1)),
                Text('no watermark', style: ts(14, c: C.dim)),
              ]),
            ]),
          ).animate().fadeIn(duration: 400.ms).slideX(begin: -.15, end: 0, duration: 600.ms, curve: Curves.easeOutBack),
          const Spacer(),
          Pressable(
            onTap: () => setState(() => menu = !menu),
            child: Container(
              width: 52, height: 52, decoration: neo(c: menu ? C.lilac : C.paper, r: 14, sh: 4),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var i = 0; i < 3; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250), curve: Curves.easeOutBack,
                    margin: const EdgeInsets.symmetric(vertical: 2.5), height: 3.5,
                    width: menu && i == 1 ? 12 : 24, decoration: BoxDecoration(color: C.ink, borderRadius: BorderRadius.circular(9)),
                  ),
              ]),
            ),
          ).animate().fadeIn(duration: 400.ms).slideX(begin: .15, end: 0, duration: 600.ms, curve: Curves.easeOutBack),
        ]),
      );

  Widget _menu() {
    final items = [
      ('Home', 0), ('history (${widget.store.items.length})', 1), ('setting', 2),
    ];
    return Container(
      width: 220, padding: const EdgeInsets.all(8), decoration: neo(r: 16, sh: 6),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < items.length; i++)
          Pressable(
            onTap: () => go(items[i].$2),
            child: Container(
              width: double.infinity, margin: const EdgeInsets.symmetric(vertical: 3),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: page == items[i].$2 ? C.lilac : Colors.transparent,
                border: page == items[i].$2 ? Border.all(color: C.ink, width: 3) : null,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(items[i].$1, style: ts(22)),
            ),
          ).animate(delay: (60 * i).ms).fadeIn(duration: 220.ms).slideX(begin: .25, end: 0, duration: 380.ms, curve: Curves.easeOutBack),
        Container(height: 3, margin: const EdgeInsets.symmetric(vertical: 6), color: C.ink),
        Pressable(
          onTap: () async {
            setState(() => menu = false);
            if (widget.store.items.isEmpty) return toast(context, 'Riwayat sudah kosong');
            if (await confirmBox(context, 'hapus semua riwayat download?')) {
              await widget.store.clear();
              if (mounted) toast(context, 'Riwayat dihapus');
            }
          },
          child: Container(
            width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Text('hapus riwayat', style: ts(22, c: const Color(0xFFC0392B))),
          ),
        ).animate(delay: 220.ms).fadeIn(duration: 220.ms),
      ]),
    ).animate().scale(begin: const Offset(.85, .85), alignment: Alignment.topRight, duration: 320.ms, curve: Curves.easeOutBack).fadeIn(duration: 160.ms);
  }
}
