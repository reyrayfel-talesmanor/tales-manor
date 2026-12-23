import 'dart:convert';

import 'package:flutter/foundation.dart';
import '../core/app_strings.dart';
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

  AppStrings get strings => AppStrings(language);

  List<Story> stories = [];
  bool loading = true;
  String? error;

  final Set<String> bookmarks = {};
  final Map<String, ReadingProgress> history = {};

  double fontSize = 18.0;
  bool darkReading = true; // mode baca gelap (hitam pekat) vs sepia lembut
  bool adsEnabled = true;
  String language = 'id';

  SharedPreferences? _prefs;

  static const _kBookmarks = 'tm_bookmarks';
  static const _kHistory = 'tm_history';
  static const _kFontSize = 'tm_font_size';
  static const _kDarkReading = 'tm_dark_reading';
  static const _kLanguage = 'tm_language';static const _kPremiumUnlocks = 'tm_premium_unlocks';

final Map<String, int> premiumUnlockExpiryMs = {};

  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      _loadPrefs();
      stories = await _repository.loadStories(language: language);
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
    if (p == null) return;final premiumRaw = p.getString(_kPremiumUnlocks);
if (premiumRaw != null && premiumRaw.isNotEmpty) {
  try {
    final decoded = jsonDecode(premiumRaw) as Map<String, dynamic>;
    decoded.forEach((id, expiry) {
      if (expiry is num) {
        premiumUnlockExpiryMs[id] = expiry.toInt();
      }
    });
  } catch (_) {
    premiumUnlockExpiryMs.clear();
  }
}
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
    adsEnabled = true;
    final savedLanguage = p.getString(_kLanguage) ?? 'id';
    language = ['id', 'en', 'zh_CN'].contains(savedLanguage)
        ? savedLanguage
        : 'id';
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

// ---------- Premium 24 Jam ----------

bool isStoryUnlocked(String storyId) {
  final expiry = premiumUnlockExpiryMs[storyId];
  if (expiry == null) return false;

  return expiry > DateTime.now().millisecondsSinceEpoch;
}

Future<void> unlockStoryFor24Hours(String storyId) async {
  final expiry = DateTime.now()
      .add(const Duration(hours: 24))
      .millisecondsSinceEpoch;

  premiumUnlockExpiryMs[storyId] = expiry;

  final data = premiumUnlockExpiryMs.map(
    (id, timestamp) => MapEntry(id, timestamp),
  );

  await _prefs?.setString(_kPremiumUnlocks, jsonEncode(data));

  notifyListeners();
}

Future<void> savePremiumUnlocks() async {
  final data = premiumUnlockExpiryMs.map(
    (id, timestamp) => MapEntry(id, timestamp),
  );

  await _prefs?.setString(_kPremiumUnlocks, jsonEncode(data));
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
  Future<void> setLanguage(String code) async {
    if (!['id', 'en', 'zh_CN'].contains(code)) return;
    if (code == language) return;

    final previousLanguage = language;
    language = code;
    loading = true;
    error = null;
    notifyListeners();

    try {
      final newStories = await _repository.loadStories(language: code);
      stories = newStories;
      await _prefs?.setString(_kLanguage, code);
    } catch (e) {
      language = previousLanguage;
      error = 'Gagal mengganti bahasa cerita.';
      debugPrint('AppState.setLanguage error: $e');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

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

}
