import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/story_cover.dart';
import 'story_detail_screen.dart';

class GenreScreen extends StatelessWidget {
  final AppState state;
  final String genre;
  const GenreScreen({super.key, required this.state, required this.genre});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final list = state.byGenre(genre);
    return Scaffold(
      appBar: AppBar(title: Text(state.strings.genre(genre))),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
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
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
