import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/tv_focus.dart';
import '../core/tv_style.dart';
import '../state/app_state.dart';
import '../widgets/tv_story_card.dart';
import 'story_detail_screen.dart';

class BookmarksScreen extends StatelessWidget {
  final AppState state;
  const BookmarksScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final m = TvMetrics.of(context);
    final list = state.bookmarkedStories;
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(m.hPad, m.vPad, m.hPad, 4),
            child: Text(state.strings.t('saved'), style: ManorTheme.display(size: m.text(26))),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: m.hPad),
            child: Text(
              '${list.length} ${state.strings.t('bookmarksSubtitle')}',
              style: ManorTheme.body(size: m.text(13), color: ManorColors.muted),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: list.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.bookmark_border, size: 48, color: ManorColors.muted),
                          const SizedBox(height: 14),
                          Text(
                            state.strings.t('emptyBookmarks'),
                            style: ManorTheme.body(size: m.text(15), color: ManorColors.muted),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            state.strings.t('emptyBookmarksHint'),
                            textAlign: TextAlign.center,
                            style: ManorTheme.body(
                              size: m.text(13),
                              color: ManorColors.muted.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(m.hPad, 4, m.hPad, 24),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final story = list[i];
                      return Row(
                        children: [
                          Expanded(
                            child: TvStoryCard(
                              story: story,
                              showSynopsis: false,
                              subtitle:
                                  '${state.strings.genre(story.genre)} · ${story.chapters.length} ${state.strings.t('chapters')}',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => StoryDetailScreen(state: state, story: story),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          TvFocusable(
                            onTap: () => state.toggleBookmark(story.id),
                            borderRadius: BorderRadius.circular(24),
                            child: const Padding(
                              padding: EdgeInsets.all(12),
                              child: Icon(Icons.bookmark, color: ManorColors.gold),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
