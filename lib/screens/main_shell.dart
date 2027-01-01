import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/tv_focus.dart';
import '../core/tv_style.dart';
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
    final m = TvMetrics.of(context);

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

        final destinations = [
          _Dest(Icons.home_outlined, Icons.home, strings.t('home')),
          _Dest(Icons.menu_book_outlined, Icons.menu_book, strings.t('explore')),
          _Dest(Icons.bookmark_border, Icons.bookmark, strings.t('saved')),
          _Dest(Icons.history, Icons.history, strings.t('history')),
          _Dest(Icons.settings_outlined, Icons.settings, strings.t('settings')),
        ];

        final body = AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: KeyedSubtree(
            key: ValueKey(_index),
            child: pages[_index],
          ),
        );

        if (m.tv) {
          // Tata letak TV: rel navigasi di kiri, konten di kanan.
          return Scaffold(
            backgroundColor: ManorColors.ink,
            body: Row(
              children: [
                _TvNavRail(
                  destinations: destinations,
                  selectedIndex: _index,
                  onSelect: (i) => setState(() => _index = i),
                ),
                Expanded(child: body),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: ManorColors.ink,
          body: body,
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: ManorColors.line)),
            ),
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                for (final d in destinations)
                  NavigationDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: d.label,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Dest {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  const _Dest(this.icon, this.selectedIcon, this.label);
}

/// Rel navigasi TV dengan cincin fokus emas.
class _TvNavRail extends StatelessWidget {
  final List<_Dest> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _TvNavRail({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 132,
      decoration: const BoxDecoration(
        color: ManorColors.charcoal,
        border: Border(right: BorderSide(color: ManorColors.line)),
      ),
      child: SafeArea(
        right: false,
        child: Column(
          children: [
            const SizedBox(height: 22),
            const Icon(Icons.auto_stories_outlined, color: ManorColors.gold, size: 30),
            const SizedBox(height: 6),
            Text(
              'TALES\nMANOR',
              textAlign: TextAlign.center,
              style: ManorTheme.display(size: 13, color: ManorColors.goldSoft)
                  .copyWith(letterSpacing: 2, height: 1.2),
            ),
            const SizedBox(height: 26),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                children: [
                  for (var i = 0; i < destinations.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _TvNavItem(
                        dest: destinations[i],
                        selected: i == selectedIndex,
                        autofocus: i == 0,
                        onTap: () => onSelect(i),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TvNavItem extends StatelessWidget {
  final _Dest dest;
  final bool selected;
  final bool autofocus;
  final VoidCallback onTap;

  const _TvNavItem({
    required this.dest,
    required this.selected,
    required this.autofocus,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TvFocusable(
      onTap: onTap,
      autofocus: autofocus,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? ManorColors.burgundy.withOpacity(0.55) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              selected ? dest.selectedIcon : dest.icon,
              color: selected ? ManorColors.gold : ManorColors.muted,
              size: 26,
            ),
            const SizedBox(height: 4),
            Text(
              dest.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ManorTheme.body(
                size: 12.5,
                color: selected ? ManorColors.goldSoft : ManorColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
