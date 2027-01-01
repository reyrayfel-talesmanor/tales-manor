import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/tv_focus.dart';
import '../core/tv_style.dart';
import '../state/app_state.dart';
import '../widgets/tv_story_card.dart';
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
    final m = TvMetrics.of(context);
    final list = state.historyList;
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
                  child: Text(
                    state.strings.t('readingHistory'),
                    style: ManorTheme.display(size: m.text(26)),
                  ),
                ),
                if (list.isNotEmpty)
                  TvFocusable(
                    onTap: () => _confirmClear(context),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Text(
                        state.strings.t('clearAll'),
                        style: TextStyle(color: ManorColors.goldSoft, fontSize: m.text(14)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: m.hPad),
            child: Text(
              '${list.length} ${state.strings.t('historySubtitle')}',
              style: ManorTheme.body(size: m.text(13), color: ManorColors.muted),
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
                          style: ManorTheme.body(size: m.text(15), color: ManorColors.muted),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(m.hPad, 4, m.hPad, 24),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final p = list[i];
                      final story = state.storyById(p.storyId);
                      if (story == null) return const SizedBox.shrink();
                      final ch = story.chapters[p.chapterIndex.clamp(0, story.chapters.length - 1).toInt()];
                      return Row(
                        children: [
                          Expanded(
                            child: TvStoryCard(
                              story: story,
                              showSynopsis: false,
                              subtitle:
                                  '${state.strings.t('chapter')} ${ch.number}: ${ch.title} · ${_timeAgo(p.updatedAt)}',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ReaderScreen(
                                    state: state,
                                    story: story,
                                    initialChapter: p.chapterIndex,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          TvFocusable(
                            onTap: () => state.removeHistory(story.id),
                            borderRadius: BorderRadius.circular(24),
                            child: const Padding(
                              padding: EdgeInsets.all(12),
                              child: Icon(Icons.close, size: 20, color: ManorColors.muted),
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
          TvButton(
            label: state.strings.t('cancel'),
            onTap: () => Navigator.pop(ctx),
          ),
          TvButton(
            label: state.strings.t('delete'),
            primary: true,
            onTap: () {
              state.clearHistory();
              Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }
}
