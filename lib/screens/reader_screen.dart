import 'package:flutter/material.dart';

import '../core/ads_service.dart';
import '../core/theme.dart';
import '../models/story.dart';
import '../state/app_state.dart';
import '../widgets/banner_ad_widget.dart';

class ReaderScreen extends StatefulWidget {
  final AppState state;
  final Story story;
  final int initialChapter;

  const ReaderScreen({
    super.key,
    required this.state,
    required this.story,
    this.initialChapter = 0,
  });

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late int _chapterIndex;
  final ScrollController _scroll = ScrollController();
  bool _showChrome = true;

  @override
  void initState() {
    super.initState();
    _chapterIndex = widget.initialChapter.clamp(0, widget.story.chapters.length - 1).toInt();
    // Ditunda ke frame berikutnya agar notifyListeners tidak terjadi saat fase build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _recordAndCount();
    });
  }

  void _recordAndCount() {
    widget.state.recordProgress(widget.story.id, _chapterIndex);
    final chapterNumber = widget.story.chapters[_chapterIndex].number;
    AdsService.onChapterOpened(widget.story.id, chapterNumber);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _goToChapter(int index) {
    if (index < 0 || index >= widget.story.chapters.length) return;

    final movingForward = index > _chapterIndex;
    setState(() => _chapterIndex = index);
    widget.state.recordProgress(widget.story.id, _chapterIndex);

    if (movingForward) {
      final chapterNumber = widget.story.chapters[_chapterIndex].number;
      AdsService.onChapterOpened(widget.story.id, chapterNumber);
    }

    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final state = widget.state;
    final chapter = widget.story.chapters[_chapterIndex];
    final isDark = state.darkReading;

    final bg = isDark ? ManorColors.ink : const Color(0xFFF3EAD8);
    final fg = isDark ? ManorColors.softWhite : const Color(0xFF2A2118);
    final titleColor = isDark ? ManorColors.ivory : const Color(0xFF1E1710);
    final muted = isDark ? ManorColors.muted : const Color(0xFF7A6A55);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: _showChrome ? 56 : 0,
              child: _showChrome
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.arrow_back, color: titleColor),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  widget.story.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: ManorTheme.display(size: 16, color: titleColor),
                                ),
                                Text(
                                  '${state.strings.t('chapter')} ${chapter.number} / ${widget.story.chapters.length}',
                                  style: ManorTheme.body(size: 11, color: muted),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: state.strings.t('readerSettings'),
                            icon: Icon(Icons.text_fields, color: titleColor),
                            onPressed: () => _showReaderSettings(context),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),

            // Isi bab
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _showChrome = !_showChrome),
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${state.strings.t('chapter').toUpperCase()} ${chapter.number}',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 2.4,
                          color: isDark ? ManorColors.gold : const Color(0xFF8A6A2F),
                          fontFamily: 'EBGaramond',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        chapter.title,
                        style: ManorTheme.display(size: 28, color: titleColor),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: 44,
                        height: 1.5,
                        color: isDark ? ManorColors.gold.withOpacity(0.6) : const Color(0xFF8A6A2F),
                      ),
                      const SizedBox(height: 22),
                      ...chapter.paragraphs.map(
                        (p) => Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: Text(
                            p,
                            style: ManorTheme.body(
                              size: state.fontSize,
                              color: fg,
                              height: 1.75,
                            ),
                            textAlign: TextAlign.justify,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _NavButton(
                              label: state.strings.t('previous'),
                              icon: Icons.chevron_left,
                              enabled: _chapterIndex > 0,
                              dark: isDark,
                              onTap: () => _goToChapter(_chapterIndex - 1),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _NavButton(
                              label: _chapterIndex < widget.story.chapters.length - 1 ? state.strings.t('nextChapter') : state.strings.t('finished'),
                              icon: Icons.chevron_right,
                              iconAfter: true,
                              enabled: _chapterIndex < widget.story.chapters.length - 1,
                              dark: isDark,
                              onTap: () => _goToChapter(_chapterIndex + 1),
                            ),
                          ),
                        ],
                      ),
                      if (_chapterIndex == widget.story.chapters.length - 1)
                        Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: Center(
                            child: Text(
                              '— ${state.strings.t('end')} —',
                              style: ManorTheme.display(size: 18, color: muted),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // Banner iklan di bawah, tidak mengganggu area baca
            BannerAdWidget(enabled: state.adsEnabled),
          ],
        ),
      ),
    );
  }

  void _showReaderSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ManorColors.charcoal,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final state = widget.state;
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: ManorColors.muted.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(state.strings.t('textSize'), style: ManorTheme.display(size: 19)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove, color: ManorColors.goldSoft),
                        onPressed: () async {
                          await state.setFontSize(state.fontSize - 1);
                          setSheetState(() {});
                          if (mounted) setState(() {});
                        },
                      ),
                      Expanded(
                        child: Slider(
                          value: state.fontSize,
                          min: 14,
                          max: 28,
                          divisions: 14,
                          activeColor: ManorColors.gold,
                          inactiveColor: ManorColors.line,
                          label: state.fontSize.round().toString(),
                          onChanged: (v) async {
                            await state.setFontSize(v);
                            setSheetState(() {});
                            if (mounted) setState(() {});
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add, color: ManorColors.goldSoft),
                        onPressed: () async {
                          await state.setFontSize(state.fontSize + 1);
                          setSheetState(() {});
                          if (mounted) setState(() {});
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(state.strings.t('darkMode'), style: ManorTheme.body(size: 15, color: ManorColors.ivory)),
                      ),
                      Switch(
                        value: state.darkReading,
                        activeColor: ManorColors.gold,
                        onChanged: (v) async {
                          await state.setDarkReading(v);
                          setSheetState(() {});
                          if (mounted) setState(() {});
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.darkReading
                        ? state.strings.t('darkModeDescription')
                        : state.strings.t('sepiaDescription'),
                    style: ManorTheme.body(size: 12.5, color: ManorColors.muted),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _NavButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool iconAfter;
  final bool enabled;
  final bool dark;
  final VoidCallback onTap;

  const _NavButton({
    required this.label,
    required this.icon,
    this.iconAfter = false,
    required this.enabled,
    required this.dark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = enabled
        ? (dark ? ManorColors.goldSoft : const Color(0xFF6B4E1E))
        : (dark ? ManorColors.muted.withOpacity(0.4) : const Color(0xFFB0A48E));
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (!iconAfter) Icon(icon, size: 20, color: color),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ManorTheme.body(size: 13.5, color: color),
          ),
        ),
        if (iconAfter) Icon(icon, size: 20, color: color),
      ],
    );
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: enabled
                ? (dark ? ManorColors.gold.withOpacity(0.35) : const Color(0xFFB89B5E))
                : (dark ? ManorColors.line : const Color(0xFFD8CCB4)),
          ),
        ),
        child: child,
      ),
    );
  }
}
