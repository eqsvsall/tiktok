import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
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

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: page == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) setState(() => page = 0);
        },
        child: ListenableBuilder(
          listenable: widget.store,
          builder: (context, _) {
            final s = widget.store;
            final pages = [HomePage(s), HistoryPage(s), SettingsPage(s)];
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: (C.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
                  .copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: C.bg),
              child: Scaffold(
                extendBody: true,
                backgroundColor: C.bg,
                body: SafeArea(
                  bottom: false,
                  child: Column(children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                      child: Row(children: [
                        SizedBox(width: 30, height: 30, child: CustomPaint(painter: TikLogoPainter(1))),
                        const SizedBox(width: 12),
                        Text('TiktokDL', style: ts(28)),
                      ]),
                    ),
                    Expanded(
                      child: IndexedStack(index: page, children: [
                        for (var i = 0; i < pages.length; i++) TickerMode(enabled: page == i, child: pages[i]),
                      ]),
                    ),
                  ]),
                ),
                bottomNavigationBar: GlassTabBar.bottom(
                  selectedIndex: page,
                  onTabSelected: (i) {
                    FocusScope.of(context).unfocus();
                    setState(() => page = i);
                  },
                  tabs: const [
                    GlassTab(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Beranda'),
                    GlassTab(icon: Icon(Icons.history), activeIcon: Icon(Icons.history), label: 'Riwayat'),
                    GlassTab(icon: Icon(Icons.settings_outlined), activeIcon: Icon(Icons.settings), label: 'Setelan'),
                  ],
                ),
              ),
            );
          },
        ),
      );
}
