import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'splash.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.dark,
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
          useMaterial3: true, fontFamily: kFont, scaffoldBackgroundColor: C.bg,
          colorScheme: ColorScheme.fromSeed(seedColor: C.pink, brightness: Brightness.light).copyWith(primary: C.ink, surface: C.bg),
          textSelectionTheme: const TextSelectionThemeData(cursorColor: C.ink, selectionColor: Color(0x55FFB8D9), selectionHandleColor: C.ink),
        ),
        home: SplashScreen(store),
      );
}
