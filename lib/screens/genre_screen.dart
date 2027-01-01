import 'package:flutter/material.dart';

import '../core/tv_style.dart';
import '../state/app_state.dart';
import '../widgets/tv_story_card.dart';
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
    final m = TvMetrics.of(context);
    final list = state.byGenre(genre);
    return Scaffold(
      appBar: AppBar(title: Text(state.strings.genre(genre))),
      body: m.tv
          ? GridView.builder(
              padding: EdgeInsets.fromLTRB(m.hPad, 12, m.hPad, 32),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: m.gridColumns,
                mainAxisSpacing: 18,
                crossAxisSpacing: 18,
                childAspectRatio: 1.55,
              ),
              itemCount: list.length,
              itemBuilder: (context, i) {
                final story = list[i];
                return TvStoryCard(
                  story: story,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => StoryDetailScreen(state: state, story: story),
                    ),
                  ),
                );
              },
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final story = list[i];
                return TvStoryCard(
                  story: story,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => StoryDetailScreen(state: state, story: story),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
