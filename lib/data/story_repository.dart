import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/story.dart';

/// Sumber data cerita.
///
/// Saat ini seluruh cerita dimuat dari bundled seed JSON di `assets/data/`.
/// Untuk migrasi ke Supabase / panel admin eksternal nanti, cukup ganti
/// implementasi [loadStories] (mis. panggil REST Supabase lalu parse dengan
/// [Story.fromJson]) tanpa mengubah layar atau state aplikasi.
class StoryRepository {
  static const List<String> genreFiles = [
    'assets/data/dark_fantasy.json',
    'assets/data/horror.json',
    'assets/data/psychological_thriller.json',
    'assets/data/mystery.json',
    'assets/data/dark_romance.json',
    'assets/data/gothic_tales.json',
  ];

  static const List<String> genres = [
    'Dark Fantasy',
    'Horror',
    'Psychological Thriller',
    'Mystery',
    'Dark Romance',
    'Gothic Tales',
  ];

  Future<List<Story>> loadStories() async {
    final stories = <Story>[];
    for (final file in genreFiles) {
      final raw = await rootBundle.loadString(file);
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final list = decoded['stories'] as List<dynamic>;
      for (final item in list) {
        stories.add(Story.fromJson(item as Map<String, dynamic>));
      }
    }
    return stories;
  }
}
