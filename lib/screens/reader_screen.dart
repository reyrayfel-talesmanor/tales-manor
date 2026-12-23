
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
  bool _unlocking = false;

  bool get _isUnlocked =>
      !widget.story.isPremium ||
      widget.state.isStoryUnlocked(widget.story.id);

  @override
  void initState() {
    super.initState();

    _chapterIndex = widget.initialChapter
        .clamp(0, widget.story.chapters.length - 1)
        .toInt();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (_isUnlocked) {
        _recordAndCount();
      }
    });
  }

  void _recordAndCount() {
    if (!_isUnlocked) return;

    widget.state.recordProgress(widget.story.id, _chapterIndex);

    final chapterNumber =
        widget.story.chapters[_chapterIndex].number;

    AdsService.onChapterOpened(
      widget.story.id,
      chapterNumber,
    );
  }

  Future<void> _watchRewardedVideo() async {
    if (_unlocking || _isUnlocked) return;

    setState(() => _unlocking = true);

    bool completed = false;

    try {
      await AdsService.showRewardedVideo(
        onVideoCompleted: () {
          completed = true;
          widget.state.unlockStoryFor24Hours(widget.story.id);
        },
      );

      if (!mounted) return;

      if (completed) {
        _recordAndCount();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Iklan belum selesai. Cerita masih terkunci.',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Iklan belum dapat diputar. Coba lagi nanti.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _unlocking = false);
      }
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _goToChapter(int index) {
    if (!_isUnlocked) return;

    if (index < 0 || index >= widget.story.chapters.length) {
      return;
    }

    final movingForward = index > _chapterIndex;

    setState(() => _chapterIndex = index);

    widget.state.recordProgress(
      widget.story.id,
      _chapterIndex,
    );

    if (movingForward) {
      final chapterNumber =
          widget.story.chapters[_chapterIndex].number;

      AdsService.onChapterOpened(
        widget.story.id,
        chapterNumber,
      );
    }

    if (_scroll.hasClients) {
      _scroll.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        if (!_isUnlocked) {
          return _buildLockedScreen(context);
        }

        return _buildReader(context);
      },
    );
  }

  Widget _buildLockedScreen(BuildContext context) {
    return Scaffold(
      backgroundColor: ManorColors.ink,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(26),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  alignment: Alignment.centerLeft,
                  icon: const Icon(
                    Icons.arrow_back,
                    color: ManorColors.ivory,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: 25),
                const Icon(
                  Icons.lock_outline,
                  size: 76,
                  color: ManorColors.gold,
                ),
                const SizedBox(height: 22),
                Text(
                  'PREMIUM STORY',
                  textAlign: TextAlign.center,
                  style: ManorTheme.display(
                    size: 27,
                    color: ManorColors.gold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.story.title,
                  textAlign: TextAlign.center,
                  style: ManorTheme.display(size: 22),
                ),
                const SizedBox(height: 14),
                Text(
                  'Cerita ini terkunci. Tonton video iklan sampai selesai '
                  'untuk membuka akses membaca selama 24 jam.',
                  textAlign: TextAlign.center,
                  style: ManorTheme.body(
                    size: 15,
                    color: ManorColors.muted,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _unlocking ? null : _watchRewardedVideo,
                    icon: _unlocking
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.play_circle_outline),
                    label: Text(
                      _unlocking
                          ? 'Memuat iklan...'
                          : 'Tonton Iklan · Buka 24 Jam',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ManorColors.gold,
                      foregroundColor: ManorColors.ink,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Kembali ke cerita',
                    style: TextStyle(color: ManorColors.ivory),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReader(BuildContext context) {
    final state = widget.state;
    final chapter = widget.story.chapters[_chapterIndex];

    final isDark = state.darkReading;
    final bg = isDark
        ? ManorColors.ink
        : const Color(0xFFF3EAD8);
    final fg = isDark
        ? ManorColors.softWhite
        : const Color(0xFF2A2118);
    final titleColor = isDark
        ? ManorColors.ivory
        : const Color(0xFF1E1710);
    final muted = isDark
        ? ManorColors.muted
        : const Color(0xFF7A6A55);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: _showChrome ? 56 : 0,
              child: _showChrome
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.arrow_back,
                              color: titleColor,
                            ),
                            onPressed: () =>
                                Navigator.of(context).pop(),
                          ),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  widget.story.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: ManorTheme.display(
                                    size: 16,
                                    color: titleColor,
                                  ),
                                ),
                                Text(
                                  '${state.strings.t('chapter')} '
                                  '${chapter.number} / '
                                  '${widget.story.chapters.length}',
                                  style: ManorTheme.body(
                                    size: 11,
                                    color: muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: state.strings.t('readerSettings'),
                            icon: Icon(
                              Icons.text_fields,
                              color: titleColor,
                            ),
                            onPressed: () =>
                                _showReaderSettings(context),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(
                  () => _showChrome = !_showChrome,
                ),
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${state.strings.t('chapter').toUpperCase()} '
                        '${chapter.number}',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 2.4,
                          color: isDark
                              ? ManorColors.gold
                              : const Color(0xFF8A6A2F),
                          fontFamily: 'EBGaramond',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        chapter.title,
                        style: ManorTheme.display(
                          size: 28,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: 44,
                        height: 1.5,
                        color: isDark
                            ? ManorColors.gold.withOpacity(0.6)
                            : const Color(0xFF8A6A2F),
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
                              onTap: () =>
                                  _goToChapter(_chapterIndex - 1),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _NavButton(
                              label: _chapterIndex <
                                      widget.story.chapters.length - 1
                                  ? state.strings.t('nextChapter')
                                  : state.strings.t('finished'),
                              icon: Icons.chevron_right,
                              iconAfter: true,
                              enabled: _chapterIndex <
                                  widget.story.chapters.length - 1,
                              dark: isDark,
                              onTap: () =>
                                  _goToChapter(_chapterIndex + 1),
                            ),
                          ),
                        ],
                      ),
                      if (_chapterIndex ==
                          widget.story.chapters.length - 1)
                        Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: Center(
                            child: Text(
                              '— ${state.strings.t('end')} —',
                              style: ManorTheme.display(
                                size: 18,
                                color: muted,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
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
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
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
                  Text(
                    state.strings.t('textSize'),
                    style: ManorTheme.display(size: 19),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.remove,
                          color: ManorColors.goldSoft,
                        ),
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
                        icon: const Icon(
                          Icons.add,
                          color: ManorColors.goldSoft,
                        ),
                        onPressed: () async {
                          await state.setFontSize(state.fontSize + 1);
                          setSheetState(() {});
                          if (mounted) setState(() {});
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      state.strings.t('darkMode'),
                      style: ManorTheme.body(
                        size: 14,
                        color: ManorColors.ivory,
                      ),
                    ),
                    value: state.darkReading,
                    activeColor: ManorColors.gold,
                    onChanged: (value) async {
                      await state.setDarkReading(value);
                      setSheetState(() {});
                      if (mounted) setState(() {});
                    },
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
  final bool enabled;
  final bool dark;
  final bool iconAfter;
  final VoidCallback onTap;

  const _NavButton({
    required this.label,
    required this.icon,
    required this.enabled,
    required this.dark,
    required this.onTap,
    this.iconAfter = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = dark
        ? ManorColors.gold
        : const Color(0xFF8A6A2F);

    return OutlinedButton.icon(
      onPressed: enabled ? onTap : null,
      icon: iconAfter
          ? const SizedBox.shrink()
          : Icon(icon, size: 18),
      label: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (iconAfter) Icon(icon, size: 18),
        ],
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color.withOpacity(0.45)),
      ),
    );
  }
}
