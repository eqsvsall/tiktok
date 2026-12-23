import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  Widget build(BuildContext context) {
    final c = context.c;
    return PopScope(
      canPop: page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        setState(() => page = 0);
      },
      child: Scaffold(
        backgroundColor: c.bg,
        extendBody: true,
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: c.brightness == Brightness.dark ? Brightness.light : Brightness.dark,
          ),
          child: IndexedStack(
            index: page,
            children: [
              HomePage(widget.store),
              HistoryPage(widget.store),
              SettingsPage(widget.store),
            ],
          ),
        ),
        bottomNavigationBar: GlassNavBar(
          index: page,
          onChanged: (i) => setState(() => page = i),
          items: const [
            (icon: Icons.home_outlined, active: Icons.home_rounded, label: 'Beranda'),
            (icon: Icons.history_outlined, active: Icons.history_rounded, label: 'Riwayat'),
            (icon: Icons.settings_outlined, active: Icons.settings_rounded, label: 'Setelan'),
          ],
        ),
      ),
    );
  }
}
