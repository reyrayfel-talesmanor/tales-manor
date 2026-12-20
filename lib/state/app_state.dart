import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/story_repository.dart';
import '../models/story.dart';

class ReadingProgress {
  final String storyId;
  final int chapterIndex;
  final DateTime updatedAt;

  const ReadingProgress({
    required this.storyId,
    required this.chapterIndex,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'storyId': storyId,
        'chapterIndex': chapterIndex,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ReadingProgress.fromJson(Map<String, dynamic> j) => ReadingProgress(
        storyId: j['storyId'] as String,
        chapterIndex: j['chapterIndex'] as int,
        updatedAt: DateTime.tryParse(j['updatedAt'] as String? ?? '') ?? DateTime.now(),
      );
}

/// State global aplikasi: daftar cerita, bookmark, riwayat baca, pengaturan.
/// Semua data pengguna disimpan lokal lewat SharedPreferences (offline).
class AppState extends ChangeNotifier {
  final StoryRepository _repository = StoryRepository();

  List<Story> stories = [];
  bool loading = true;
  String? error;

  final Set<String> bookmarks = {};
  final Map<String, ReadingProgress> history = {};

  double fontSize = 18.0;
  bool darkReading = true; // mode baca gelap (hitam pekat) vs sepia lembut
  bool adsEnabled = true;

  SharedPreferences? _prefs;

  static const _kBookmarks = 'tm_bookmarks';
  static const _kHistory = 'tm_history';
  static const _kFontSize = 'tm_font_size';
  static const _kDarkReading = 'tm_dark_reading';
  static const _kAds = 'tm_ads_enabled';

  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      _loadPrefs();
      stories = await _repository.loadStories();
    } catch (e) {
      error = 'Gagal memuat perpustakaan cerita.';
      debugPrint('AppState.init error: $e');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void _loadPrefs() {
    final p = _prefs;
    if (p == null) return;
    final bm = p.getStringList(_kBookmarks) ?? [];
    bookmarks.addAll(bm);
    final histRaw = p.getString(_kHistory);
    if (histRaw != null && histRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(histRaw) as Map<String, dynamic>;
        decoded.forEach((k, v) {
          history[k] = ReadingProgress.fromJson(v as Map<String, dynamic>);
        });
      } catch (_) {}
    }
    fontSize = p.getDouble(_kFontSize) ?? 18.0;
    darkReading = p.getBool(_kDarkReading) ?? true;
    adsEnabled = p.getBool(_kAds) ?? true;
  }

  Future<void> _saveBookmarks() async {
    await _prefs?.setStringList(_kBookmarks, bookmarks.toList());
  }

  Future<void> _saveHistory() async {
    final map = history.map((k, v) => MapEntry(k, v.toJson()));
    await _prefs?.setString(_kHistory, jsonEncode(map));
  }

  // ---------- Cerita ----------
  Story? storyById(String id) {
    for (final s in stories) {
      if (s.id == id) return s;
    }
    return null;
  }

  List<Story> get featuredStories => stories.where((s) => s.featured).toList();

  List<Story> byGenre(String genre) => stories.where((s) => s.genre == genre).toList();

  List<Story> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return stories;
    return stories.where((s) {
      return s.title.toLowerCase().contains(q) ||
          s.author.toLowerCase().contains(q) ||
          s.genre.toLowerCase().contains(q) ||
          s.synopsis.toLowerCase().contains(q);
    }).toList();
  }

  // ---------- Bookmark ----------
  bool isBookmarked(String storyId) => bookmarks.contains(storyId);

  Future<void> toggleBookmark(String storyId) async {
    if (bookmarks.contains(storyId)) {
      bookmarks.remove(storyId);
    } else {
      bookmarks.add(storyId);
    }
    notifyListeners();
    await _saveBookmarks();
  }

  List<Story> get bookmarkedStories {
    final list = stories.where((s) => bookmarks.contains(s.id)).toList();
    list.sort((a, b) => a.title.compareTo(b.title));
    return list;
  }

  // ---------- Riwayat ----------
  ReadingProgress? progressFor(String storyId) => history[storyId];

  Future<void> recordProgress(String storyId, int chapterIndex) async {
    history[storyId] = ReadingProgress(
      storyId: storyId,
      chapterIndex: chapterIndex,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _saveHistory();
  }

  Future<void> removeHistory(String storyId) async {
    history.remove(storyId);
    notifyListeners();
    await _saveHistory();
  }

  Future<void> clearHistory() async {
    history.clear();
    notifyListeners();
    await _saveHistory();
  }

  List<ReadingProgress> get historyList {
    final list = history.values.toList();
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  /// Cerita yang sedang dibaca (untuk "Lanjutkan Membaca").
  ReadingProgress? get lastRead {
    final list = historyList;
    return list.isEmpty ? null : list.first;
  }

  // ---------- Pengaturan ----------
  Future<void> setFontSize(double size) async {
    fontSize = size.clamp(14.0, 28.0).toDouble();
    notifyListeners();
    await _prefs?.setDouble(_kFontSize, fontSize);
  }

  Future<void> setDarkReading(bool value) async {
    darkReading = value;
    notifyListeners();
    await _prefs?.setBool(_kDarkReading, value);
  }

  Future<void> setAdsEnabled(bool value) async {
    adsEnabled = value;
    notifyListeners();
    await _prefs?.setBool(_kAds, value);
  }
}
