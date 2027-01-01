import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/ads_service.dart';
import '../core/theme.dart';
import '../core/tv_focus.dart';
import '../core/tv_style.dart';
import '../models/story.dart';
import '../state/app_state.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/tv_story_card.dart';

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
  final FocusNode _readerFocus = FocusNode(debugLabel: 'reader-scroll');
  bool _showChrome = true;

  @override
  void initState() {
    super.initState();
    _chapterIndex = widget.initialChapter.clamp(0, widget.story.chapters.length - 1).toInt();
    // Ditunda ke frame berikutnya agar notifyListeners tidak terjadi saat fase build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _recordAndCount();
        _readerFocus.requestFocus();
      }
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
    _readerFocus.dispose();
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
    _readerFocus.requestFocus();
  }

  /// Scroll halus untuk D-pad. Mengembalikan true bila masih bisa bergerak.
  bool _scrollBy(double delta) {
    if (!_scroll.hasClients) return false;
    final pos = _scroll.position;
    final target = (pos.pixels + delta).clamp(pos.minScrollExtent, pos.maxScrollExtent);
    if ((target - pos.pixels).abs() < 0.5) return false;
    _scroll.animateTo(
      target,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
    );
    return true;
  }

  KeyEventResult _onReaderKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final step = MediaQuery.sizeOf(context).height * 0.22;

    if (key == LogicalKeyboardKey.arrowDown) {
      _scrollBy(step);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _scrollBy(-step);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.pageDown) {
      _scrollBy(step * 2);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.pageUp) {
      _scrollBy(-step * 2);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      _goToChapter(_chapterIndex + 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      _goToChapter(_chapterIndex - 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.mediaPlayPause) {
      setState(() => _showChrome = !_showChrome);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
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
    final m = TvMetrics.of(context);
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
              height: _showChrome ? (m.tv ? 68 : 56) : 0,
              child: _showChrome
                  ? Padding(
                      padding: EdgeInsets.symmetric(horizontal: m.tv ? 16 : 8),
                      child: Row(
                        children: [
                          TvFocusable(
                            onTap: () => Navigator.of(context).pop(),
                            borderRadius: BorderRadius.circular(24),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Icon(Icons.arrow_back, color: titleColor, size: m.tv ? 28 : 24),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  widget.story.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: ManorTheme.display(size: m.text(16), color: titleColor),
                                ),
                                Text(
                                  '${state.strings.t('chapter')} ${chapter.number} / ${widget.story.chapters.length}',
                                  style: ManorTheme.body(size: m.text(11), color: muted),
                                ),
                              ],
                            ),
                          ),
                          TvFocusable(
                            onTap: () => _showReaderSettings(context),
                            borderRadius: BorderRadius.circular(24),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Icon(Icons.text_fields, color: titleColor, size: m.tv ? 28 : 24),
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),

            // Isi bab — dapat difokuskan dan di-scroll dengan D-pad.
            Expanded(
              child: Focus(
                focusNode: _readerFocus,
                onKeyEvent: _onReaderKey,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _showChrome = !_showChrome),
                  child: SingleChildScrollView(
                    controller: _scroll,
                    padding: EdgeInsets.fromLTRB(
                      m.tv ? m.hPad : 24,
                      m.tv ? 20 : 12,
                      m.tv ? m.hPad : 24,
                      m.tv ? 56 : 40,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: m.tv ? 900 : double.infinity),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${state.strings.t('chapter').toUpperCase()} ${chapter.number}',
                              style: TextStyle(
                                fontSize: m.tv ? 13 : 11,
                                letterSpacing: 2.4,
                                color: isDark ? ManorColors.gold : const Color(0xFF8A6A2F),
                                fontFamily: 'EBGaramond',
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              chapter.title,
                              style: ManorTheme.display(size: m.text(28), color: titleColor),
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
                                    size: state.fontSize * (m.tv ? 1.12 : 1.0),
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
                                    label: _chapterIndex < widget.story.chapters.length - 1
                                        ? state.strings.t('nextChapter')
                                        : state.strings.t('finished'),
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
                                    style: ManorTheme.display(size: m.text(18), color: muted),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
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
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final state = widget.state;
            final m = TvMetrics.of(ctx);
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(m.tv ? 48 : 20, 16, m.tv ? 48 : 20, 28),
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
                    Text(state.strings.t('textSize'), style: ManorTheme.display(size: m.text(19))),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        TvFocusable(
                          onTap: () async {
                            await state.setFontSize(state.fontSize - 1);
                            setSheetState(() {});
                            if (mounted) setState(() {});
                          },
                          borderRadius: BorderRadius.circular(24),
                          child: const Padding(
                            padding: EdgeInsets.all(10),
                            child: Icon(Icons.remove, color: ManorColors.goldSoft),
                          ),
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
                        TvFocusable(
                          onTap: () async {
                            await state.setFontSize(state.fontSize + 1);
                            setSheetState(() {});
                            if (mounted) setState(() {});
                          },
                          borderRadius: BorderRadius.circular(24),
                          child: const Padding(
                            padding: EdgeInsets.all(10),
                            child: Icon(Icons.add, color: ManorColors.goldSoft),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            state.strings.t('darkMode'),
                            style: ManorTheme.body(size: m.text(15), color: ManorColors.ivory),
                          ),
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
                      style: ManorTheme.body(size: m.text(12.5), color: ManorColors.muted),
                    ),
                    const SizedBox(height: 12),
                    TvButton(
                      label: state.strings.t('cancel'),
                      onTap: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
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
    final m = TvMetrics.of(context);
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
            style: ManorTheme.body(size: m.text(13.5), color: color),
          ),
        ),
        if (iconAfter) Icon(icon, size: 20, color: color),
      ],
    );
    return TvFocusable(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: m.tv ? 16 : 12, horizontal: 8),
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
