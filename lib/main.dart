import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'splash.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final store = await AppStore.load();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: store.isDark ? Brightness.light : Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
  ));
  runApp(TikApp(store));
}

class TikApp extends StatelessWidget {
  final AppStore store;
  const TikApp(this.store, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final dark = store.isDark;
        SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        ));
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'TiktokDL',
          theme: AppTheme.of(AppColors.light),
          darkTheme: AppTheme.of(AppColors.dark),
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          home: SplashScreen(store),
        );
      },
    );
  }
}
