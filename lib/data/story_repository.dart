import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/story.dart';

class StoryRepository {
  static const List<String> genreFiles = [
    'dark_fantasy.json',
    'horror.json',
    'psychological_thriller.json',
    'mystery.json',
    'dark_romance.json',
    'gothic_tales.json',
  ];

  static const List<String> premiumGenreFiles = [
    'premium_dark_absurd.json',
    'premium_dark_fantasy.json',
    'premium_gothic_horror.json',
    'premium_mystery_thriller.json',
    'premium_psychological_horror.json',
  ];

  static const List<String> genres = [
    'Dark Fantasy',
    'Horror',
    'Psychological Thriller',
    'Mystery',
    'Dark Romance',
    'Gothic Tales',
  ];

  Future<List<Story>> loadStories({String language = 'id'}) async {
    const supportedLanguages = ['id', 'en', 'zh_CN'];

    if (!supportedLanguages.contains(language)) {
      throw ArgumentError('Bahasa tidak didukung: $language');
    }

    final stories = <Story>[];

    // Muat semua cerita lama.
    for (final file in genreFiles) {
      final path = language == 'id'
          ? 'assets/data/$file'
          : 'assets/data/$language/$file';

      final raw = await rootBundle.loadString(path);
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final list = decoded['stories'] as List<dynamic>;

      for (final item in list) {
        stories.add(Story.fromJson(item as Map<String, dynamic>));
      }
    }

    // Tambahkan 20 cerita Premium khusus bahasa Indonesia.
    if (language == 'id') {
      for (final file in premiumGenreFiles) {
        final path = 'assets/data/$file';

        final raw = await rootBundle.loadString(path);
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final list = decoded['stories'] as List<dynamic>;

        for (final item in list) {
          final storyJson = Map<String, dynamic>.from(
            item as Map<String, dynamic>,
          );

          // Semua cerita Premium menggunakan akses 24 jam.
          storyJson['isPremium'] = true;
          storyJson['status'] = 'PREMIUM';
          storyJson['rewardType'] = 'REWARDED_AD';
          storyJson['unlock'] = '24_HOURS';

          stories.add(Story.fromJson(storyJson));
        }
      }
    }

    return stories;
  }
}
