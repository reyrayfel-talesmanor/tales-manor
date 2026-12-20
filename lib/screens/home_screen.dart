import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/story.dart';
import '../state/app_state.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/native_ad_widget.dart';
import '../widgets/story_cover.dart';
import 'genre_screen.dart';
import 'reader_screen.dart';
import 'search_screen.dart';
import 'story_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppState state;
  final VoidCallback onOpenLibrary;
  const HomeScreen({super.key, required this.state, required this.onOpenLibrary});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (state.loading) {
      return const Center(child: CircularProgressIndicator(color: ManorColors.gold));
    }
    if (state.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(state.error!, style: ManorTheme.body(), textAlign: TextAlign.center),
        ),
      );
    }

    final featured = state.featuredStories;
    final last = state.lastRead;
    final lastStory = last == null ? null : state.storyById(last.storyId);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('TALES MANOR', style: ManorTheme.display(size: 26).copyWith(letterSpacing: 3)),
                        const SizedBox(height: 2),
                        Text(
                          state.strings.t('homeSubtitle'),
                          style: ManorTheme.body(size: 13, color: ManorColors.muted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SearchScreen(state: state)),
                    ),
                    icon: const Icon(Icons.search, color: ManorColors.goldSoft),
                    tooltip: state.strings.t('search'),
                  ),
                ],
              ),
            ),
          ),

          // Banner cerita unggulan
          if (featured.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: SizedBox(
                  height: 250,
                  child: _FeaturedCarousel(stories: featured, state: state),
                ),
              ),
            ),

          // Lanjutkan membaca
          if (lastStory != null && last != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: _ContinueCard(
                  state: state,
                  story: lastStory,
                  chapterIndex: last.chapterIndex,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ReaderScreen(
                        state: state,
                        story: lastStory,
                        initialChapter: last.chapterIndex,
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // Genre
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 10),
              child: Row(
                children: [
                  Text(state.strings.t('exploreGenres'), style: ManorTheme.display(size: 21)),
                  const Spacer(),
                  TextButton(
                    onPressed: onOpenLibrary,
                    child: Text(state.strings.t('all'), style: const TextStyle(color: ManorColors.goldSoft)),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: 6,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final genre = _genres[i];
                  return _GenreChip(
                    label: genre,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => GenreScreen(state: state, genre: genre)),
                    ),
                  );
                },
              ),
            ),
          ),

          // Native Ad
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 22),
              child: NativeAdWidget(enabled: state.adsEnabled),
            ),
          ),

          // Pilihan editor / semua cerita
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
              child: Text(state.strings.t('oldestShelf'), style: ManorTheme.display(size: 21)),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 232,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: state.stories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, i) {
                  final story = state.stories[i];
                  return GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => StoryDetailScreen(state: state, story: story)),
                    ),
                    child: SizedBox(
                      width: 118,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StoryCover(story: story, width: 118, height: 168),
                          const SizedBox(height: 8),
                          Text(
                            story.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: ManorTheme.body(size: 13, color: ManorColors.ivory, height: 1.25),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
          SliverToBoxAdapter(
            child: BannerAdWidget(enabled: state.adsEnabled),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  static const _genres = [
    'Dark Fantasy',
    'Horror',
    'Psychological Thriller',
    'Mystery',
    'Dark Romance',
    'Gothic Tales',
  ];
}

class _FeaturedCarousel extends StatefulWidget {
  final List<Story> stories;
  final AppState state;
  const _FeaturedCarousel({required this.stories, required this.state});

  @override
  State<_FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<_FeaturedCarousel> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.88);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: _controller,
      itemCount: widget.stories.length,
      itemBuilder: (context, i) => _FeaturedBanner(story: widget.stories[i], state: widget.state),
    );
  }
}

class _FeaturedBanner extends StatelessWidget {
  final Story story;
  final AppState state;
  const _FeaturedBanner({required this.story, required this.state});

  @override
  Widget build(BuildContext context) {
    final palette = ManorColors.covers[story.accentIndex % ManorColors.covers.length];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => StoryDetailScreen(state: state, story: story)),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [palette[0], palette[1]],
            ),
            border: Border.all(color: ManorColors.gold.withOpacity(0.3)),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                bottom: -30,
                child: Icon(
                  Icons.auto_stories,
                  size: 190,
                  color: ManorColors.gold.withOpacity(0.07),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: ManorColors.ink.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: ManorColors.gold.withOpacity(0.4)),
                      ),
                      child: Text(
                        '${state.strings.t('featured')} · ${state.strings.genre(story.genre).toUpperCase()}',
                        style: const TextStyle(
                          fontSize: 10,
                          letterSpacing: 1.4,
                          color: ManorColors.goldSoft,
                          fontFamily: 'EBGaramond',
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      story.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: ManorTheme.display(size: 26),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      story.tagline.isNotEmpty ? story.tagline : story.synopsis,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: ManorTheme.body(size: 13.5, color: ManorColors.softWhite.withOpacity(0.85)),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.menu_book_outlined, size: 15, color: ManorColors.goldSoft),
                        const SizedBox(width: 6),
                        Text(
                          '${story.chapters.length} ${state.strings.t('chapters')} · ${story.readingMinutes} ${state.strings.t('minutes')}',
                          style: ManorTheme.body(size: 12.5, color: ManorColors.goldSoft),
                        ),
                        const Spacer(),
                        const Icon(Icons.arrow_forward, size: 18, color: ManorColors.goldSoft),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  final AppState state;
  final Story story;
  final int chapterIndex;
  final VoidCallback onTap;
  const _ContinueCard({required this.state, required this.story, required this.chapterIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final chapter = story.chapters[chapterIndex.clamp(0, story.chapters.length - 1).toInt()];
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: ManorColors.charcoal,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ManorColors.gold.withOpacity(0.25)),
        ),
        child: Row(
          children: [
            StoryCover(story: story, width: 52, height: 72, radius: 8, showTitle: false),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.strings.t('continueReading'),
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.6,
                      color: ManorColors.gold,
                      fontFamily: 'EBGaramond',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(story.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ManorTheme.display(size: 18)),
                  const SizedBox(height: 2),
                  Text(
                    '${state.strings.t('chapter')} ${chapter.number}: ${chapter.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ManorTheme.body(size: 12.5, color: ManorColors.muted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.play_circle_outline, color: ManorColors.gold, size: 30),
          ],
        ),
      ),
    );
  }
}

class _GenreChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _GenreChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: ManorColors.charcoal,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: ManorColors.line),
        ),
        child: Text(
          label,
          style: ManorTheme.body(size: 13.5, color: ManorColors.ivory),
        ),
      ),
    );
  }
}
