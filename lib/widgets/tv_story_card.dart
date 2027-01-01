import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/tv_focus.dart';
import '../core/tv_style.dart';
import '../models/story.dart';
import 'story_cover.dart';

/// Kartu cerita yang dapat difokuskan dengan remote Fire TV.
/// Dipakai di rak horizontal (home), daftar (perpustakaan, bookmark,
/// riwayat, pencarian) dan grid TV.
class TvStoryCard extends StatelessWidget {
  final Story story;
  final VoidCallback onTap;
  final bool showSynopsis;
  final bool showBookmark;
  final bool isBookmarked;
  final bool autofocus;
  final FocusNode? focusNode;
  final String? subtitle;
  final String? trailingLabel;

  const TvStoryCard({
    super.key,
    required this.story,
    required this.onTap,
    this.showSynopsis = true,
    this.showBookmark = false,
    this.isBookmarked = false,
    this.autofocus = false,
    this.focusNode,
    this.subtitle,
    this.trailingLabel,
  });

  @override
  Widget build(BuildContext context) {
    final m = TvMetrics.of(context);
    final coverW = m.tv ? 96.0 : 58.0;
    final coverH = m.tv ? 132.0 : 80.0;

    return TvFocusable(
      onTap: onTap,
      autofocus: autofocus,
      focusNode: focusNode,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: EdgeInsets.all(m.tv ? 16 : 12),
        decoration: BoxDecoration(
          color: ManorColors.charcoal,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ManorColors.line),
        ),
        child: Row(
          children: [
            StoryCover(story: story, width: coverW, height: coverH, radius: 8, showTitle: false),
            SizedBox(width: m.tv ? 18 : 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    story.genre.toUpperCase(),
                    style: TextStyle(
                      fontSize: m.tv ? 11 : 9.5,
                      letterSpacing: 1.4,
                      color: ManorColors.gold,
                      fontFamily: 'EBGaramond',
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    story.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ManorTheme.display(size: m.tv ? 22 : 18),
                  ),
                  if (showSynopsis) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle ?? story.synopsis,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: ManorTheme.body(
                        size: m.tv ? 14 : 12.5,
                        color: ManorColors.muted,
                        height: 1.35,
                      ),
                    ),
                  ] else if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ManorTheme.body(size: m.tv ? 14 : 12.5, color: ManorColors.muted),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    trailingLabel ??
                        '${story.chapters.length} ${story.chapters.length == 1 ? 'chapter' : 'chapters'} · ${story.readingMinutes} min',
                    style: ManorTheme.body(
                      size: m.tv ? 12.5 : 11.5,
                      color: ManorColors.goldSoft.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
            if (showBookmark && isBookmarked)
              const Padding(
                padding: EdgeInsets.only(left: 6),
                child: Icon(Icons.bookmark, size: 18, color: ManorColors.gold),
              ),
          ],
        ),
      ),
    );
  }
}

/// Kartu sampul vertikal untuk rak horizontal di beranda.
class TvRailCard extends StatelessWidget {
  final Story story;
  final VoidCallback onTap;
  final bool autofocus;
  final FocusNode? focusNode;

  const TvRailCard({
    super.key,
    required this.story,
    required this.onTap,
    this.autofocus = false,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    final m = TvMetrics.of(context);
    final w = m.railCoverWidth;
    final h = m.railCoverHeight;

    return TvFocusable(
      onTap: onTap,
      autofocus: autofocus,
      focusNode: focusNode,
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: w,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StoryCover(story: story, width: w, height: h),
            const SizedBox(height: 8),
            Text(
              story.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: ManorTheme.body(
                size: m.tv ? 15 : 13,
                color: ManorColors.ivory,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol aksi yang dapat difokuskan (menggantikan ElevatedButton/TextButton
/// agar cincin fokus emas konsisten di seluruh aplikasi).
class TvButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool primary;
  final bool autofocus;
  final FocusNode? focusNode;
  final bool expand;

  const TvButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.primary = false,
    this.autofocus = false,
    this.focusNode,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final m = TvMetrics.of(context);
    final enabled = onTap != null;
    final fg = primary ? ManorColors.ink : ManorColors.goldSoft;
    final bg = primary ? ManorColors.gold : ManorColors.charcoal;

    final content = Container(
      padding: EdgeInsets.symmetric(
        horizontal: m.tv ? 22 : 16,
        vertical: m.tv ? 14 : 11,
      ),
      decoration: BoxDecoration(
        color: enabled ? bg : bg.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: primary ? Colors.transparent : ManorColors.gold.withOpacity(0.35),
        ),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: m.tv ? 22 : 18, color: enabled ? fg : fg.withOpacity(0.4)),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ManorTheme.body(
                size: m.tv ? 17 : 14.5,
                color: enabled ? fg : fg.withOpacity(0.4),
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );

    return TvFocusable(
      onTap: onTap,
      autofocus: autofocus,
      focusNode: focusNode,
      borderRadius: BorderRadius.circular(12),
      child: content,
    );
  }
}

/// Chip genre yang dapat difokuskan.
class TvChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool autofocus;
  final FocusNode? focusNode;

  const TvChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.autofocus = false,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    final m = TvMetrics.of(context);
    return TvFocusable(
      onTap: onTap,
      autofocus: autofocus,
      focusNode: focusNode,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: m.tv ? 20 : 14,
          vertical: m.tv ? 12 : 8,
        ),
        decoration: BoxDecoration(
          color: selected ? ManorColors.burgundy : ManorColors.charcoal,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? ManorColors.gold.withOpacity(0.5) : ManorColors.line,
          ),
        ),
        child: Text(
          label,
          style: ManorTheme.body(
            size: m.tv ? 15 : 13,
            color: selected ? ManorColors.ivory : ManorColors.softWhite,
          ),
        ),
      ),
    );
  }
}
