import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/story_cover.dart';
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
    final list = _genre == 'Semua' ? state.stories : state.byGenre(_genre);

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
            child: Row(
              children: [
                Expanded(child: Text(state.strings.t('library'), style: ManorTheme.display(size: 26))),
                IconButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => SearchScreen(state: state)),
                  ),
                  icon: const Icon(Icons.search, color: ManorColors.goldSoft),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              '${state.stories.length} ${state.strings.t('stories')} · 6 ${state.strings.t('genres')} · 480 ${state.strings.t('chapters')}',
              style: ManorTheme.body(size: 13, color: ManorColors.muted),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _genres.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final g = _genres[i];
                final selected = g == _genre;
                return GestureDetector(
                  onTap: () => setState(() => _genre = g),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? ManorColors.burgundy : ManorColors.charcoal,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? ManorColors.gold.withOpacity(0.5) : ManorColors.line,
                      ),
                    ),
                    child: Text(
                      g == 'Semua' ? state.strings.t('all') : state.strings.genre(g),
                      style: ManorTheme.body(
                        size: 13,
                        color: selected ? ManorColors.ivory : ManorColors.softWhite,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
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
                return GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => StoryDetailScreen(state: state, story: story)),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: ManorColors.charcoal,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: ManorColors.line),
                    ),
                    child: Row(
                      children: [
                        StoryCover(story: story, width: 58, height: 80, radius: 8, showTitle: false),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                state.strings.genre(story.genre).toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  letterSpacing: 1.4,
                                  color: ManorColors.gold,
                                  fontFamily: 'EBGaramond',
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                story.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: ManorTheme.display(size: 18),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                story.synopsis,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: ManorTheme.body(size: 12.5, color: ManorColors.muted, height: 1.35),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${story.chapters.length} ${state.strings.t('chapters')} · ${story.readingMinutes} ${state.strings.t('minutes')}',
                                style: ManorTheme.body(size: 11.5, color: ManorColors.goldSoft.withOpacity(0.8)),
                              ),
                            ],
                          ),
                        ),
                        if (state.isBookmarked(story.id))
                          const Padding(
                            padding: EdgeInsets.only(left: 6),
                            child: Icon(Icons.bookmark, size: 18, color: ManorColors.gold),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
