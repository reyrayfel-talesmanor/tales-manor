import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/tv_focus.dart';
import '../core/tv_style.dart';
import '../state/app_state.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/tv_story_card.dart';
import 'search_screen.dart';
import 'story_detail_screen.dart';

class LibraryScreen extends StatefulWidget {
  final AppState state;
  const LibraryScreen({super.key, required this.state});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _genre = 'Semua';

  static const _genres = [
    'Semua',
    'Dark Fantasy',
    'Horror',
    'Psychological Thriller',
    'Mystery',
    'Dark Romance',
    'Gothic Tales',
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final state = widget.state;
    final m = TvMetrics.of(context);
    final list = _genre == 'Semua' ? state.stories : state.byGenre(_genre);

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(m.hPad, m.vPad, m.hPad, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(state.strings.t('library'), style: ManorTheme.display(size: m.text(26))),
                ),
                TvFocusable(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => SearchScreen(state: state)),
                  ),
                  borderRadius: BorderRadius.circular(24),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Icon(Icons.search, color: ManorColors.goldSoft, size: m.tv ? 30 : 24),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: m.hPad),
            child: Text(
              '${state.stories.length} ${state.strings.t('stories')} · 6 ${state.strings.t('genres')} · 480 ${state.strings.t('chapters')}',
              style: ManorTheme.body(size: m.text(13), color: ManorColors.muted),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: m.tv ? 56 : 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: m.hPad),
              itemCount: _genres.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final g = _genres[i];
                return TvChip(
                  label: g == 'Semua' ? state.strings.t('all') : state.strings.genre(g),
                  selected: g == _genre,
                  onTap: () => setState(() => _genre = g),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: m.tv
                ? _buildGrid(context, state, list, m)
                : _buildList(context, state, list, m),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, AppState state, List list, TvMetrics m) {
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(m.hPad, 8, m.hPad, 24),
      itemCount: list.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        if (i == list.length) {
          return Padding(
            padding: const EdgeInsets.only(top: 8),
            child: BannerAdWidget(enabled: state.adsEnabled),
          );
        }
        final story = list[i];
        return TvStoryCard(
          story: story,
          showBookmark: true,
          isBookmarked: state.isBookmarked(story.id),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => StoryDetailScreen(state: state, story: story)),
          ),
        );
      },
    );
  }

  /// Grid TV: kartu besar, 3–5 kolom, navigasi D-pad dua dimensi.
  Widget _buildGrid(BuildContext context, AppState state, List list, TvMetrics m) {
    final columns = m.gridColumns;
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(m.hPad, 8, m.hPad, 32),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: 18,
        crossAxisSpacing: 18,
        childAspectRatio: 1.55,
      ),
      itemCount: list.length,
      itemBuilder: (context, i) {
        final story = list[i];
        return TvStoryCard(
          story: story,
          showBookmark: true,
          isBookmarked: state.isBookmarked(story.id),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => StoryDetailScreen(state: state, story: story)),
          ),
        );
      },
    );
  }
}
