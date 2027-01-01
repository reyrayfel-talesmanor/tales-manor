import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/tv_focus.dart';
import '../core/tv_style.dart';
import '../models/story.dart';
import '../state/app_state.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/story_cover.dart';
import '../widgets/tv_story_card.dart';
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
    final m = TvMetrics.of(context);
    final progress = state.progressFor(story.id);
    final bookmarked = state.isBookmarked(story.id);
    final palette = ManorColors.covers[story.accentIndex % ManorColors.covers.length];

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: m.tv ? 260 : 300,
              pinned: true,
              backgroundColor: ManorColors.ink,
              leading: TvFocusable(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(24),
                child: const Padding(
                  padding: EdgeInsets.all(10),
                  child: Icon(Icons.arrow_back),
                ),
              ),
              actions: [
                TvFocusable(
                  onTap: () async {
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
                  borderRadius: BorderRadius.circular(24),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Icon(
                      bookmarked ? Icons.bookmark : Icons.bookmark_border,
                      color: bookmarked ? ManorColors.gold : ManorColors.ivory,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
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
                        child: StoryCover(
                          story: story,
                          width: m.tv ? 130 : 150,
                          height: m.tv ? 182 : 210,
                          radius: 14,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: m.tv ? 1100 : double.infinity),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(m.hPad, 18, m.hPad, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.strings.genre(story.genre).toUpperCase(),
                          style: TextStyle(
                            fontSize: m.tv ? 13 : 11,
                            letterSpacing: 2,
                            color: ManorColors.gold,
                            fontFamily: 'EBGaramond',
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(story.title, style: ManorTheme.display(size: m.text(30))),
                        const SizedBox(height: 6),
                        Text(
                          '${state.strings.t('by')} ${story.author}',
                          style: ManorTheme.body(size: m.text(14), color: ManorColors.muted),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _MetaPill(icon: Icons.menu_book_outlined, label: '${story.chapters.length} ${state.strings.t('chapters')}'),
                            _MetaPill(icon: Icons.schedule, label: '${story.readingMinutes} ${state.strings.t('minutes')}'),
                            _MetaPill(icon: Icons.text_snippet_outlined, label: '${story.totalWords} ${state.strings.t('words')}'),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text(state.strings.t('synopsis'), style: ManorTheme.display(size: m.text(20))),
                        const SizedBox(height: 8),
                        Text(
                          story.synopsis,
                          style: ManorTheme.body(size: m.text(15.5), height: 1.65),
                        ),
                        const SizedBox(height: 22),
                        TvButton(
                          label: progress != null
                              ? '${state.strings.t('continue')} · ${state.strings.t('chapter')} ${story.chapters[progress.chapterIndex.clamp(0, story.chapters.length - 1).toInt()].number}'
                              : state.strings.t('readNow'),
                          icon: progress != null ? Icons.play_arrow_rounded : Icons.auto_stories,
                          primary: true,
                          expand: true,
                          autofocus: true,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ReaderScreen(
                                state: state,
                                story: story,
                                initialChapter: progress?.chapterIndex ?? 0,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 26),
                        Text(state.strings.t('chapterList'), style: ManorTheme.display(size: m.text(20))),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverList.builder(
              itemCount: story.chapters.length,
              itemBuilder: (context, i) {
                final ch = story.chapters[i];
                final isCurrent = progress?.chapterIndex == i;
                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: m.tv ? 1100 : double.infinity),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(m.hPad, 0, m.hPad, 8),
                      child: TvFocusable(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ReaderScreen(state: state, story: story, initialChapter: i),
                          ),
                        ),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: m.tv ? 18 : 14,
                            vertical: m.tv ? 16 : 12,
                          ),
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
                                width: 34,
                                child: Text(
                                  '${ch.number}',
                                  style: ManorTheme.display(size: m.text(18), color: ManorColors.gold),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  ch.title,
                                  style: ManorTheme.body(size: m.text(14.5), color: ManorColors.ivory),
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
                    ),
                  ),
                );
              },
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(m.hPad, 12, m.hPad, 28),
                child: BannerAdWidget(enabled: state.adsEnabled),
              ),
            ),
          ],
        ),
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
    final m = TvMetrics.of(context);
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
          Text(label, style: ManorTheme.body(size: m.text(11.5), color: ManorColors.softWhite)),
        ],
      ),
    );
  }
}
