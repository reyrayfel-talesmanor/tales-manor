import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/story.dart';

class StoryCover extends StatelessWidget {
  final Story story;
  final double width;
  final double height;
  final double radius;
  final bool showTitle;

  const StoryCover({
    super.key,
    required this.story,
    this.width = 120,
    this.height = 170,
    this.radius = 12,
    this.showTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    final palette =
        ManorColors.covers[story.accentIndex % ManorColors.covers.length];

    final initial = story.title.trim().isEmpty
        ? '?'
        : story.title.trim()[0].toUpperCase();

    Widget fallbackCover() {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: palette,
          ),
          border: Border.all(
            color: ManorColors.gold.withOpacity(0.35),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: 8,
              left: 8,
              right: 8,
              bottom: 8,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius - 4),
                  border: Border.all(
                    color: ManorColors.gold.withOpacity(0.18),
                    width: 0.8,
                  ),
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    initial,
                    style: ManorTheme.display(
                      size: height * 0.34,
                      color: ManorColors.goldSoft.withOpacity(0.9),
                    ),
                  ),
                  if (showTitle)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        story.title.toUpperCase(),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Cormorant',
                          fontSize:
                              (width * 0.105).clamp(9.0, 14.0).toDouble(),
                          letterSpacing: 1.0,
                          color: ManorColors.ivory.withOpacity(0.85),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final coverPath = story.cover;

    if (coverPath == null || coverPath.isEmpty) {
      return fallbackCover();
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: ManorColors.gold.withOpacity(0.35),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(
          coverPath,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return fallbackCover();
          },
        ),
      ),
    );
  }
}
