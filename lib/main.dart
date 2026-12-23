import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'splash.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final store = await AppStore.load();
  runApp(LiquidGlassWidgets.wrap(child: TikApp(store)));
}

class TikApp extends StatelessWidget {
  final AppStore store;
  const TikApp(this.store, {super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (_, __) {
          C.dark = store.dark;
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'TiktokDL',
            theme: ThemeData(
              useMaterial3: true,
              scaffoldBackgroundColor: C.bg,
              colorScheme: ColorScheme.fromSeed(seedColor: C.pink, brightness: store.dark ? Brightness.dark : Brightness.light),
            ),
            home: SplashScreen(store),
          );
        },
      );
}
