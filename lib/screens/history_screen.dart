import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/story_cover.dart';
import 'reader_screen.dart';

class HistoryScreen extends StatelessWidget {
  final AppState state;
  const HistoryScreen({super.key, required this.state});

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return state.strings.t('justNow');
    if (diff.inMinutes < 60) return '${diff.inMinutes} ${state.strings.t('minutesAgo')}';
    if (diff.inHours < 24) return '${diff.inHours} ${state.strings.t('hoursAgo')}';
    if (diff.inDays < 30) return '${diff.inDays} ${state.strings.t('daysAgo')}';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final list = state.historyList;
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
            child: Row(
              children: [
                Expanded(child: Text(state.strings.t('readingHistory'), style: ManorTheme.display(size: 26))),
                if (list.isNotEmpty)
                  TextButton(
                    onPressed: () => _confirmClear(context),
                    child: Text(state.strings.t('clearAll'), style: const TextStyle(color: ManorColors.goldSoft)),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              '${list.length} ${state.strings.t('historySubtitle')}',
              style: ManorTheme.body(size: 13, color: ManorColors.muted),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: list.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.history, size: 48, color: ManorColors.muted),
                        const SizedBox(height: 14),
                        Text(
                          state.strings.t('emptyHistory'),
                          style: ManorTheme.body(size: 15, color: ManorColors.muted),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final p = list[i];
                      final story = state.storyById(p.storyId);
                      if (story == null) return const SizedBox.shrink();
                      final ch = story.chapters[p.chapterIndex.clamp(0, story.chapters.length - 1).toInt()];
                      return GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ReaderScreen(
                              state: state,
                              story: story,
                              initialChapter: p.chapterIndex,
                            ),
                          ),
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
                              StoryCover(story: story, width: 52, height: 72, radius: 8, showTitle: false),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(story.title, style: ManorTheme.display(size: 17)),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${state.strings.t('chapter')} ${ch.number}: ${ch.title}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: ManorTheme.body(size: 12.5, color: ManorColors.softWhite),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _timeAgo(p.updatedAt),
                                      style: ManorTheme.body(size: 11.5, color: ManorColors.muted),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, size: 18, color: ManorColors.muted),
                                onPressed: () => state.removeHistory(story.id),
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

  void _confirmClear(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ManorColors.charcoal,
        title: Text(state.strings.t('deleteHistoryTitle'), style: ManorTheme.display(size: 20)),
        content: Text(
          state.strings.t('deleteHistoryMessage'),
          style: ManorTheme.body(size: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(state.strings.t('cancel'), style: const TextStyle(color: ManorColors.muted)),
          ),
          TextButton(
            onPressed: () {
              state.clearHistory();
              Navigator.pop(ctx);
            },
            child: Text(state.strings.t('delete'), style: const TextStyle(color: ManorColors.gold)),
          ),
        ],
      ),
    );
  }
}
