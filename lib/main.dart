import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'splash.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final store = await AppStore.load();
  runApp(TikApp(store));
}

class TikApp extends StatelessWidget {
  final AppStore store;
  const TikApp(this.store, {super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        // rebuilds the whole app -- including the MaterialApp's own theme below --
        // whenever store.setDark() flips the light/dark mode
        listenable: store,
        builder: (context, _) {
          SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: store.isDark ? Brightness.light : Brightness.dark,
          ));
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'TikTok Download',
            theme: ThemeData(
              useMaterial3: true, fontFamily: kFont, scaffoldBackgroundColor: C.bg,
              brightness: store.isDark ? Brightness.dark : Brightness.light,
              colorScheme: ColorScheme.fromSeed(seedColor: C.blue, brightness: store.isDark ? Brightness.dark : Brightness.light)
                  .copyWith(primary: C.blue, surface: C.bg),
              textSelectionTheme: TextSelectionThemeData(cursorColor: C.blue, selectionColor: C.blue.withOpacity(.3), selectionHandleColor: C.blue),
            ),
            home: SplashScreen(store),
          );
        },
      );
}
