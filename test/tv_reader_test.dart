import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tales_manor/core/theme.dart';
import 'package:tales_manor/core/tv_focus.dart';
import 'package:tales_manor/screens/reader_screen.dart';
import 'package:tales_manor/state/app_state.dart';

/// QA reader Fire TV: D-pad atas/bawah menggulir, kiri/kanan pindah bab.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppState> buildState(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await tester.runAsync(() => state.init());
    return state;
  }

  testWidgets('D-pad menggulir halaman baca dan berpindah bab', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = await buildState(tester);
    final story = state.stories.first;

    await tester.pumpWidget(MaterialApp(
      theme: ManorTheme.dark(),
      builder: (context, child) => DpadScope(
        child: TvShortcuts(child: FocusMemory(child: child ?? const SizedBox())),
      ),
      home: ReaderScreen(state: state, story: story, initialChapter: 0),
    ));
    await tester.pump(const Duration(milliseconds: 500));

    final scrollable = find.byType(SingleChildScrollView);
    expect(scrollable, findsOneWidget);

    final controller = tester.widget<SingleChildScrollView>(scrollable).controller!;
    expect(controller.offset, 0);

    // D-pad bawah menggulir ke bawah.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(controller.offset, greaterThan(0), reason: 'D-pad bawah harus menggulir');

    // D-pad atas kembali ke atas.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(controller.offset, lessThan(1));

    // D-pad kanan pindah ke bab berikutnya.
    expect(find.textContaining('1 / 8'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('2 / 8'), findsOneWidget);

    // D-pad kiri kembali ke bab sebelumnya.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('1 / 8'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Tombol BACK keluar dari reader', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = await buildState(tester);
    final story = state.stories.first;

    await tester.pumpWidget(MaterialApp(
      theme: ManorTheme.dark(),
      builder: (context, child) => DpadScope(
        child: TvShortcuts(child: FocusMemory(child: child ?? const SizedBox())),
      ),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ReaderScreen(state: state, story: story),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(ReaderScreen), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.byType(ReaderScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
