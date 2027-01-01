import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/ads_service.dart';
import 'core/theme.dart';
import 'core/tv.dart';
import 'core/tv_focus.dart';
import 'screens/splash_screen.dart';
import 'state/app_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Deteksi perangkat TV (Fire TV / Android TV) sebelum UI dibuat.
  await Tv.init();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: ManorColors.charcoal,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // TV: lanskap 16:9. Ponsel: potret seperti sebelumnya.
  if (Tv.isTv) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  } else {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  final state = AppState();
  await state.init();
  // Tunggu AdMob selesai diinisialisasi sebelum UI dibuat.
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
      builder: (context, child) {
        return DpadScope(
          child: TvShortcuts(
            child: FocusMemory(
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
      home: SplashScreen(state: state),
    );
  }
}
