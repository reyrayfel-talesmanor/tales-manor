import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/ads_service.dart';
import 'core/theme.dart';
import 'screens/splash_screen.dart';
import 'state/app_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: ManorColors.charcoal,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  final state = AppState();
  await state.init();

  await AdsService.testStartIoConnection();
  await AdsService.init();

  runApp(TalesManorApp(state: state));
}

class TalesManorApp extends StatelessWidget {
  final AppState state;

  const TalesManorApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TALES MANOR',
      debugShowCheckedModeBanner: false,
      theme: ManorTheme.dark(),
      home: SplashScreen(state: state),
    );
  }
}
