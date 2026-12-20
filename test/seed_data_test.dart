import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tales_manor/models/story.dart';

/// Test integritas seed data: 60 cerita, 6 genre, 8 bab per cerita, 480 bab.
void main() {
  const files = [
    'assets/data/dark_fantasy.json',
    'assets/data/horror.json',
    'assets/data/psychological_thriller.json',
    'assets/data/mystery.json',
    'assets/data/dark_romance.json',
    'assets/data/gothic_tales.json',
  ];

  test('seed data berisi 60 cerita dan 480 bab yang valid', () {
    final stories = <Story>[];
    for (final f in files) {
      final raw = File(f).readAsStringSync();
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final list = decoded['stories'] as List<dynamic>;
      expect(list.length, 10, reason: '$f harus berisi 10 cerita');
      for (final item in list) {
        stories.add(Story.fromJson(item as Map<String, dynamic>));
      }
    }

    expect(stories.length, 60);
    expect(stories.map((s) => s.id).toSet().length, 60, reason: 'ID harus unik');
    expect(stories.map((s) => s.genre).toSet().length, 6);

    var chapters = 0;
    for (final s in stories) {
      expect(s.chapters.length, 8, reason: '${s.id} harus punya 8 bab');
      expect(s.title.trim().isNotEmpty, true);
      expect(s.synopsis.trim().length, greaterThan(40));
      for (var i = 0; i < s.chapters.length; i++) {
        final c = s.chapters[i];
        expect(c.number, i + 1);
        expect(c.title.trim().isNotEmpty, true);
        expect(c.paragraphs.length, greaterThanOrEqualTo(3));
        chapters++;
      }
    }
    expect(chapters, 480);
  });
}
