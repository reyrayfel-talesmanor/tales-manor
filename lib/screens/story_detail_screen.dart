import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/story.dart';
import '../state/app_state.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/story_cover.dart';
import 'reader_screen.dart';

class StoryDetailScreen extends StatelessWidget {
  final AppState state;
  final Story story;
  const StoryDetailScreen({super.key, required this.state, required this.story});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final progress = state.progressFor(story.id);
    final bookmarked = state.isBookmarked(story.id);
    final palette = ManorColors.covers[story.accentIndex % ManorColors.covers.length];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: ManorColors.ink,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              IconButton(
                tooltip: bookmarked ? state.strings.t('removeSaved') : state.strings.t('saveStory'),
                icon: Icon(
                  bookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: bookmarked ? ManorColors.gold : ManorColors.ivory,
                ),
                onPressed: () async {
                  await state.toggleBookmark(story.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(bookmarked ? state.strings.t('removedMessage') : state.strings.t('savedMessage')),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  }
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [palette[0], palette[1], ManorColors.ink],
                  ),
                ),
                child: SafeArea(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 30),
                      child: StoryCover(story: story, width: 150, height: 210, radius: 14),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.strings.genre(story.genre).toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      letterSpacing: 2,
                      color: ManorColors.gold,
                      fontFamily: 'EBGaramond',
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(story.title, style: ManorTheme.display(size: 30)),
                  const SizedBox(height: 6),
                  Text(
                    '${state.strings.t('by')} ${story.author}',
                    style: ManorTheme.body(size: 14, color: ManorColors.muted),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _MetaPill(icon: Icons.menu_book_outlined, label: '${story.chapters.length} ${state.strings.t('chapters')}'),
                      const SizedBox(width: 8),
                      _MetaPill(icon: Icons.schedule, label: '${story.readingMinutes} ${state.strings.t('minutes')}'),
                      const SizedBox(width: 8),
                      _MetaPill(icon: Icons.text_snippet_outlined, label: '${story.totalWords} ${state.strings.t('words')}'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(state.strings.t('synopsis'), style: ManorTheme.display(size: 20)),
                  const SizedBox(height: 8),
                  Text(
                    story.synopsis,
                    style: ManorTheme.body(size: 15.5, height: 1.65),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ManorColors.gold,
                        foregroundColor: ManorColors.ink,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        textStyle: const TextStyle(
                          fontFamily: 'EBGaramond',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.4,
                        ),
                      ),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ReaderScreen(
                            state: state,
                            story: story,
                            initialChapter: progress?.chapterIndex ?? 0,
                          ),
                        ),
                      ),
                      icon: Icon(progress != null ? Icons.play_arrow_rounded : Icons.auto_stories),
                      label: Text(
                        progress != null
                            ? '${state.strings.t('continue')} · ${state.strings.t('chapter')} ${story.chapters[progress.chapterIndex.clamp(0, story.chapters.length - 1).toInt()].number}'
                            : state.strings.t('readNow'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Text(state.strings.t('chapterList'), style: ManorTheme.display(size: 20)),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          SliverList.builder(
            itemCount: story.chapters.length,
            itemBuilder: (context, i) {
              final ch = story.chapters[i];
              final isCurrent = progress?.chapterIndex == i;
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ReaderScreen(state: state, story: story, initialChapter: i),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: isCurrent ? ManorColors.burgundy.withOpacity(0.35) : ManorColors.charcoal,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isCurrent ? ManorColors.gold.withOpacity(0.4) : ManorColors.line,
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 30,
                          child: Text(
                            '${ch.number}',
                            style: ManorTheme.display(size: 18, color: ManorColors.gold),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            ch.title,
                            style: ManorTheme.body(size: 14.5, color: ManorColors.ivory),
                          ),
                        ),
                        if (isCurrent)
                          const Icon(Icons.bookmark, size: 16, color: ManorColors.gold)
                        else
                          const Icon(Icons.chevron_right, size: 18, color: ManorColors.muted),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: BannerAdWidget(enabled: state.adsEnabled),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ManorColors.charcoal,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ManorColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: ManorColors.goldSoft),
          const SizedBox(width: 5),
          Text(label, style: ManorTheme.body(size: 11.5, color: ManorColors.softWhite)),
        ],
      ),
    );
  }
}
