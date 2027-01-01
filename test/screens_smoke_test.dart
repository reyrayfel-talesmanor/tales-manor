import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tales_manor/core/theme.dart';
import 'package:tales_manor/core/tv_focus.dart';
import 'package:tales_manor/screens/bookmarks_screen.dart';
import 'package:tales_manor/screens/genre_screen.dart';
import 'package:tales_manor/screens/history_screen.dart';
import 'package:tales_manor/screens/library_screen.dart';
import 'package:tales_manor/screens/search_screen.dart';
import 'package:tales_manor/screens/settings_screen.dart';
import 'package:tales_manor/screens/story_detail_screen.dart';
import 'package:tales_manor/state/app_state.dart';

/// Smoke test semua layar pada ukuran TV 1080p dan ponsel potret.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppState> buildState(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await tester.runAsync(() => state.init());
    return state;
  }

  Widget wrap(Widget home) {
    return MaterialApp(
      theme: ManorTheme.dark(),
      builder: (context, child) => DpadScope(
        child: TvShortcuts(child: FocusMemory(child: child ?? const SizedBox())),
      ),
      home: Scaffold(body: home),
    );
  }

  for (final size in const [Size(1920, 1080), Size(1080, 1920)]) {
    testWidgets('semua layar render tanpa error @ ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final state = await buildState(tester);
      final story = state.stories.first;

      final screens = <Widget>[
        LibraryScreen(state: state),
        BookmarksScreen(state: state),
        HistoryScreen(state: state),
        SettingsScreen(state: state),
        GenreScreen(state: state, genre: story.genre),
        SearchScreen(state: state),
        StoryDetailScreen(state: state, story: story),
      ];

      for (final screen in screens) {
        await tester.pumpWidget(wrap(screen));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull, reason: '${screen.runtimeType} gagal dirender');
      }
    });
  }
}
