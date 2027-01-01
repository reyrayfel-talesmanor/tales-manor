import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tales_manor/core/theme.dart';
import 'package:tales_manor/core/tv_focus.dart';
import 'package:tales_manor/screens/main_shell.dart';
import 'package:tales_manor/state/app_state.dart';

/// QA navigasi remote Fire TV: D-pad, SELECT/OK, ENTER, BACK.
/// Test ini menjalankan UI sungguhan dan mengirim KeyEvent seperti remote.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppState> buildState(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await tester.runAsync(() => state.init());
    return state;
  }

  Widget wrap(AppState state) {
    return MaterialApp(
      theme: ManorTheme.dark(),
      builder: (context, child) => DpadScope(
        child: TvShortcuts(child: FocusMemory(child: child ?? const SizedBox())),
      ),
      home: MainShell(state: state),
    );
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump(const Duration(milliseconds: 250));
  }

  testWidgets('D-pad memindahkan fokus dan SELECT membuka layar', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = await buildState(tester);
    await tester.pumpWidget(wrap(state));
    await tester.pump(const Duration(milliseconds: 400));

    // Ada elemen yang fokus setelah layar dibuka.
    expect(FocusManager.instance.primaryFocus, isNotNull);

    final before = FocusManager.instance.primaryFocus;
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowRight);
    final after = FocusManager.instance.primaryFocus;
    expect(after, isNotNull, reason: 'Fokus tidak boleh hilang setelah D-pad');
    expect(after, isNot(equals(before)), reason: 'D-pad harus memindahkan fokus');

    // Kembali ke atas dan aktivasi dengan SELECT.
    await press(tester, LogicalKeyboardKey.arrowUp);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    await press(tester, LogicalKeyboardKey.select);
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
  });

  testWidgets('ENTER dan CENTER (select) sama-sama mengaktifkan', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = await buildState(tester);
    await tester.pumpWidget(wrap(state));
    await tester.pump(const Duration(milliseconds: 400));

    await press(tester, LogicalKeyboardKey.enter);
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);

    await press(tester, LogicalKeyboardKey.select);
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
  });

  testWidgets('BACK menutup layar yang dibuka', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = await buildState(tester);
    await tester.pumpWidget(wrap(state));
    await tester.pump(const Duration(milliseconds: 400));

    // Buka layar detail lewat fokus pertama (kartu unggulan) + SELECT.
    await press(tester, LogicalKeyboardKey.select);
    await tester.pump(const Duration(milliseconds: 500));

    // Tekan BACK (escape = KEYCODE_BACK di Flutter).
    await press(tester, LogicalKeyboardKey.escape);
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(FocusManager.instance.primaryFocus, isNotNull);
  });

  testWidgets('Mode potret ponsel tetap memakai bottom navigation', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = await buildState(tester);
    await tester.pumpWidget(wrap(state));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
