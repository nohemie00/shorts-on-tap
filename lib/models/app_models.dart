import 'package:flutter/material.dart';

// ─── Genre ───
enum Genre {
  horror('Horror', Icons.local_fire_department, Color(0xFFFF1744)),
  comedy('Comedy', Icons.sentiment_very_satisfied, Color(0xFFFFD600)),
  drama('Drama', Icons.theater_comedy, Color(0xFF651FFF)),
  sciFi('Sci-Fi', Icons.rocket_launch, Color(0xFF00E5FF)),
  romance('Romance', Icons.favorite, Color(0xFFFF4081)),
  action('Action', Icons.bolt, Color(0xFFFF9100)),
  thriller('Thriller', Icons.visibility, Color(0xFF76FF03)),
  fantasy('Fantasy', Icons.auto_fix_high, Color(0xFFE040FB));

  final String label;
  final IconData icon;
  final Color color;
  const Genre(this.label, this.icon, this.color);
}

// ─── Tone & Manner ───
enum ToneAndManner {
  dark('Dark', Icons.dark_mode, 'Moody, suspenseful, gritty atmosphere'),
  light('Light', Icons.light_mode, 'Bright, uplifting, feel-good vibes'),
  comedic('Comedic', Icons.emoji_emotions, 'Funny, witty, humorous approach'),
  serious('Serious', Icons.psychology, 'Thoughtful, intense, dramatic feel'),
  mysterious('Mysterious', Icons.help_outline, 'Enigmatic, intriguing, suspenseful'),
  epic('Epic', Icons.castle, 'Grand, sweeping, cinematic scope'),
  intimate('Intimate', Icons.people, 'Personal, close, emotional depth'),
  surreal('Surreal', Icons.blur_on, 'Dreamlike, abstract, unconventional');

  final String label;
  final IconData icon;
  final String description;
  const ToneAndManner(this.label, this.icon, this.description);
}

// ─── Subtitle Language ───
enum SubtitleLanguage {
  english('English', 'EN', '🇺🇸'),
  spanish('Spanish', 'ES', '🇪🇸'),
  arabic('Arabic', 'AR', '🇸🇦'),
  korean('Korean', 'KO', '🇰🇷');

  final String label;
  final String code;
  final String flag;
  const SubtitleLanguage(this.label, this.code, this.flag);
}

// ─── Sequence ───
class Sequence {
  final int index;
  String sceneDescription;
  String visualPrompt;
  String dialogue;
  String subtitle;
  double duration;
  String mood;
  bool isGenerated;

  Sequence({
    required this.index,
    this.sceneDescription = '',
    this.visualPrompt = '',
    this.dialogue = '',
    this.subtitle = '',
    this.duration = 5.0,
    this.mood = '',
    this.isGenerated = false,
  });

  Sequence copyWith({
    int? index,
    String? sceneDescription,
    String? visualPrompt,
    String? dialogue,
    String? subtitle,
    double? duration,
    String? mood,
    bool? isGenerated,
  }) {
    return Sequence(
      index: index ?? this.index,
      sceneDescription: sceneDescription ?? this.sceneDescription,
      visualPrompt: visualPrompt ?? this.visualPrompt,
      dialogue: dialogue ?? this.dialogue,
      subtitle: subtitle ?? this.subtitle,
      duration: duration ?? this.duration,
      mood: mood ?? this.mood,
      isGenerated: isGenerated ?? this.isGenerated,
    );
  }
}

// ─── Project ───
class ShortsProject {
  String id;
  String title;
  Genre? genre;
  ToneAndManner? tone;
  String storyline;
  String synopsis;
  List<SubtitleLanguage> subtitleLanguages;
  List<Sequence> sequences;
  DateTime createdAt;
  ProjectStatus status;

  ShortsProject({
    String? id,
    this.title = 'Untitled Project',
    this.genre,
    this.tone,
    this.storyline = '',
    this.synopsis = '',
    List<SubtitleLanguage>? subtitleLanguages,
    List<Sequence>? sequences,
    DateTime? createdAt,
    this.status = ProjectStatus.draft,
  })  : id = id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        subtitleLanguages = subtitleLanguages ?? [SubtitleLanguage.english],
        sequences = sequences ?? List.generate(12, (i) => Sequence(index: i + 1)),
        createdAt = createdAt ?? DateTime.now();

  double get totalDuration => sequences.fold(0, (sum, s) => sum + s.duration);
  int get generatedCount => sequences.where((s) => s.isGenerated).length;
}

enum ProjectStatus {
  draft,
  synopsisGenerated,
  sequencesReady,
  generating,
  completed,
}
