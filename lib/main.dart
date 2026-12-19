import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'splash.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.light,
  ));
  final store = await AppStore.load();
  runApp(TikApp(store));
}

class TikApp extends StatelessWidget {
  final AppStore store;
  const TikApp(this.store, {super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'TikTok Download',
        theme: ThemeData(
          useMaterial3: true, fontFamily: kFont, scaffoldBackgroundColor: C.bg, brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(seedColor: C.blue, brightness: Brightness.dark).copyWith(primary: C.blue, surface: C.bg),
          textSelectionTheme: const TextSelectionThemeData(cursorColor: C.blue, selectionColor: Color(0x550A84FF), selectionHandleColor: C.blue),
        ),
        home: SplashScreen(store),
      );
}
