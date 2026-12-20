import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import 'bookmarks_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatefulWidget {
  final AppState state;

  const MainShell({super.key, required this.state});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;

    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final strings = state.strings;

        final pages = [
          HomeScreen(
            state: state,
            onOpenLibrary: () => setState(() => _index = 1),
          ),
          LibraryScreen(state: state),
          BookmarksScreen(state: state),
          HistoryScreen(state: state),
          SettingsScreen(state: state),
        ];

        return Scaffold(
          backgroundColor: ManorColors.ink,
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: KeyedSubtree(
              key: ValueKey(_index),
              child: pages[_index],
            ),
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: ManorColors.line)),
            ),
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home),
                  label: strings.t('home'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.menu_book_outlined),
                  selectedIcon: const Icon(Icons.menu_book),
                  label: strings.t('explore'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.bookmark_border),
                  selectedIcon: const Icon(Icons.bookmark),
                  label: strings.t('saved'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.history),
                  selectedIcon: const Icon(Icons.history),
                  label: strings.t('history'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings),
                  label: strings.t('settings'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
