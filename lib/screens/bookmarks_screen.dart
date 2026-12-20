import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/story_cover.dart';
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
    final list = state.bookmarkedStories;
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
            child: Text(state.strings.t('saved'), style: ManorTheme.display(size: 26)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              '${list.length} ${state.strings.t('bookmarksSubtitle')}',
              style: ManorTheme.body(size: 13, color: ManorColors.muted),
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
                            style: ManorTheme.body(size: 15, color: ManorColors.muted),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            state.strings.t('emptyBookmarksHint'),
                            textAlign: TextAlign.center,
                            style: ManorTheme.body(size: 13, color: ManorColors.muted.withOpacity(0.8)),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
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
                                    Text(story.title, style: ManorTheme.display(size: 18)),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${state.strings.genre(story.genre)} · ${story.chapters.length} ${state.strings.t('chapters')}',
                                      style: ManorTheme.body(size: 12.5, color: ManorColors.muted),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.bookmark, color: ManorColors.gold),
                                onPressed: () => state.toggleBookmark(story.id),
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
