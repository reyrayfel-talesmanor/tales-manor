class Chapter {
  final int number;
  final String title;
  final List<String> paragraphs;

  const Chapter({
    required this.number,
    required this.title,
    required this.paragraphs,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    return Chapter(
      number: json['number'] as int,
      title: json['title'] as String,
      paragraphs: (json['paragraphs'] as List<dynamic>)
          .map((e) => e.toString())
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
        'number': number,
        'title': title,
        'paragraphs': paragraphs,
      };

  int get wordCount => paragraphs.fold<int>(
      0, (sum, p) => sum + p.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length);
}

class Story {
  final String id;
  final String title;
  final String author;
  final String genre;
  final String synopsis;
  final String tagline;
  final bool featured;
  final int accentIndex;
  final List<Chapter> chapters;

  const Story({
    required this.id,
    required this.title,
    required this.author,
    required this.genre,
    required this.synopsis,
    required this.tagline,
    required this.featured,
    required this.accentIndex,
    required this.chapters,
  });

  factory Story.fromJson(Map<String, dynamic> json) {
    return Story(
      id: json['id'] as String,
      title: json['title'] as String,
      author: json['author'] as String,
      genre: json['genre'] as String,
      synopsis: json['synopsis'] as String,
      tagline: (json['tagline'] ?? '') as String,
      featured: (json['featured'] ?? false) as bool,
      accentIndex: (json['accentIndex'] ?? 0) as int,
      chapters: (json['chapters'] as List<dynamic>)
          .map((e) => Chapter.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'author': author,
        'genre': genre,
        'synopsis': synopsis,
        'tagline': tagline,
        'featured': featured,
        'accentIndex': accentIndex,
        'chapters': chapters.map((c) => c.toJson()).toList(),
      };

  Story copyWith({
    String? title,
    String? synopsis,
    bool? featured,
  }) {
    return Story(
      id: id,
      title: title ?? this.title,
      author: author,
      genre: genre,
      synopsis: synopsis ?? this.synopsis,
      tagline: tagline,
      featured: featured ?? this.featured,
      accentIndex: accentIndex,
      chapters: chapters,
    );
  }

  int get totalWords => chapters.fold(0, (s, c) => s + c.wordCount);

  int get readingMinutes => (totalWords / 200).ceil();
}
