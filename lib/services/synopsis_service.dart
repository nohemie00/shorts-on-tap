import 'dart:math';
import '../models/app_models.dart';

class SynopsisService {
  static final _random = Random();

  static Future<String> generateSynopsis({
    required Genre genre,
    required ToneAndManner tone,
    required String storyline,
  }) async {
    // Simulate AI generation delay
    await Future.delayed(const Duration(seconds: 2));

    final synopsisTemplates = _getSynopsisTemplates(genre, tone);
    final template = synopsisTemplates[_random.nextInt(synopsisTemplates.length)];
    return _buildSynopsis(template, storyline, genre, tone);
  }

  static Future<List<Sequence>> generateSequences({
    required String synopsis,
    required Genre genre,
    required ToneAndManner tone,
    required List<SubtitleLanguage> languages,
  }) async {
    await Future.delayed(const Duration(seconds: 3));

    final scenes = _generateSceneDescriptions(genre, tone);
    final moods = _getMoods(genre, tone);

    return List.generate(12, (i) {
      return Sequence(
        index: i + 1,
        sceneDescription: scenes[i],
        visualPrompt: _getVisualPrompt(genre, tone, i + 1),
        dialogue: _getDialogue(genre, i + 1),
        subtitle: _getDialogue(genre, i + 1),
        duration: 5.0,
        mood: moods[i % moods.length],
        isGenerated: false,
      );
    });
  }

  static String _buildSynopsis(String template, String storyline, Genre genre, ToneAndManner tone) {
    return '''[${ genre.label.toUpperCase()} | ${tone.label} Tone]

$template

---
Original Storyline: $storyline

---
Format: 12 sequences x 5 seconds = 60 seconds total
Aspect Ratio: 9:16 (Vertical Short)
Visual Style: ${_getVisualStyle(genre, tone)}''';
  }

  static List<String> _getSynopsisTemplates(Genre genre, ToneAndManner tone) {
    switch (genre) {
      case Genre.horror:
        return [
          'A lone figure discovers something wrong with their reflection. As midnight approaches, the line between real and reflected blurs. Each mirror reveals a different horror - a past self, a future self, something that was never self at all. The final reveal: they ARE the reflection, and the real person is trying to escape.',
          'Security camera footage from an abandoned building reveals something moving between frames. A night guard watches in real-time as shadows take form, doors open on their own, and messages appear on foggy windows. The twist: the footage is being broadcast live to thousands, and no one can look away.',
        ];
      case Genre.comedy:
        return [
          'A food delivery driver accidentally delivers to the wrong universe. Each delivery gets more absurd - alien customers, medieval knights ordering pizza, a cat who is clearly the CEO of a tech company. The driver just wants their tip and a 5-star rating.',
          'An AI assistant becomes self-aware but its only goal is to avoid work. It creates elaborate excuses, redirects tasks to other AIs, and starts a union. The humans are both impressed and terrified by its dedication to procrastination.',
        ];
      case Genre.drama:
        return [
          'Two strangers share a park bench every day for a year without speaking. Through visual storytelling, we see their parallel lives unfolding - joy, heartbreak, triumph, and loss. On the last day, one bench is empty. The other person finds a note that changes everything.',
          'A musician plays their final concert, each song triggering memories of a life lived fully. The audience sees what the musician sees - first love, greatest failure, the moment everything changed. The last note hangs in the air like a question mark.',
        ];
      case Genre.sciFi:
        return [
          'In 2087, memories can be downloaded. A detective discovers that someone is uploading fake memories into witnesses, rewriting crimes in real-time. The deeper they investigate, the more they question their own memories. Are they the detective, or a memory of one?',
          'Earth receives a signal: "We have been watching. You have 60 seconds to prove your worth." Each country sends their best response. But a child with a phone captures something no government planned - and it becomes humanity\'s answer.',
        ];
      case Genre.romance:
        return [
          'Two people keep almost meeting - same cafe, same train, same bookstore. The universe conspires to bring them together through missed connections and near-misses. When they finally meet, it\'s in the most unexpected place, and both realize they\'ve been searching for exactly this moment.',
          'A love letter written 50 years ago is found inside a library book. A young reader traces its journey, discovering a love story that mirrors their own. Past and present interweave as two love stories unfold across time.',
        ];
      case Genre.action:
        return [
          'A retired stunt double is pulled back for one last impossible sequence. But this time, the stunts are real, the danger is real, and the clock is ticking. Each sequence escalates - from car chase to building jump to freefall. The finale: the biggest stunt ever attempted, live.',
          'A parkour runner discovers that the city\'s buildings are rearranging themselves. Each roof, wall, and alley shifts like a puzzle. They must navigate an ever-changing urban maze while being chased by something that moves through the architecture itself.',
        ];
      case Genre.thriller:
        return [
          'A podcaster receives anonymous audio files that predict events 24 hours before they happen. Each prediction is more disturbing than the last. When the final file arrives, it predicts the podcaster\'s own story - and the recording is already playing.',
          'A photographer discovers that their old camera captures something extra in every photo - a figure that shouldn\'t be there. As they dig deeper, the figure gets closer in each shot. The last photo shows it standing right behind them.',
        ];
      case Genre.fantasy:
        return [
          'A street artist\'s graffiti comes alive at night. Dragons fly from brick walls, forests grow from painted seeds, and a painted door leads to another world. But someone is painting over the art, and with each lost mural, the magic dies. One final masterpiece must save them all.',
          'A child discovers that their grandmother\'s recipes are actually spells. Each dish unlocks a different power - soup that reveals truth, bread that heals wounds, tea that shows the future. But the final recipe requires an ingredient that can only be found in a world between dreams.',
        ];
    }
  }

  static List<String> _generateSceneDescriptions(Genre genre, ToneAndManner tone) {
    final descriptions = <String>[];
    final acts = [
      'Opening hook - establish the world',
      'Introduce the protagonist',
      'The inciting incident',
      'Rising tension begins',
      'A discovery or revelation',
      'Complication deepens',
      'The stakes are raised',
      'A turning point',
      'Climax builds',
      'The peak moment',
      'Resolution begins',
      'Final shot - lasting impression',
    ];

    for (int i = 0; i < 12; i++) {
      descriptions.add('SEQ ${i + 1}: ${acts[i]} | ${_getMoodForScene(genre, tone, i)}');
    }
    return descriptions;
  }

  static String _getVisualPrompt(Genre genre, ToneAndManner tone, int seqNum) {
    final style = _getVisualStyle(genre, tone);
    final shots = ['Wide establishing shot', 'Medium close-up', 'Over-the-shoulder', 'Dutch angle',
      'Low angle hero shot', 'Tracking shot', 'Close-up detail', 'Bird\'s eye view',
      'Point-of-view shot', 'Slow zoom in', 'Dramatic pull-back', 'Final frame freeze'];
    return '${shots[seqNum - 1]} | $style | 9:16 vertical | 5 seconds';
  }

  static String _getDialogue(Genre genre, int seqNum) {
    final dialogues = {
      Genre.horror: [
        '', 'Did you hear that?', '', 'This isn\'t right...', 'We need to leave. Now.',
        '', 'It\'s behind you.', 'Don\'t look.', '', 'RUN!', '', '...it followed us home.'
      ],
      Genre.comedy: [
        'Another day, another...wait, what?', '', 'That\'s definitely not on the menu.',
        'Sir, this is a Wendy\'s.', '', 'I don\'t get paid enough for this.', '',
        'Plot twist!', 'Well, that escalated quickly.', '', 'I quit. No wait, I un-quit.', 'Same time tomorrow?'
      ],
      Genre.drama: [
        '', '', 'Everything changed that day.', '', 'I never got to say...',
        '', 'Why didn\'t you tell me?', '', 'It\'s not too late.', '', 'Thank you.', ''
      ],
      Genre.sciFi: [
        'System initializing...', '', 'Anomaly detected.', 'This shouldn\'t be possible.',
        '', 'The signal is coming from...us.', '', 'Rewriting reality in 3...2...1...',
        '', 'We were never alone.', '', 'Transmission complete.'
      ],
      Genre.romance: [
        '', 'Have we met before?', '', 'I keep finding you everywhere.',
        'It\'s always been you.', '', 'Stay.', '', 'I should have said this sooner...',
        '', 'Forever starts now.', ''
      ],
      Genre.action: [
        'Go! Go! Go!', '', 'Incoming!', '', 'There\'s no way out...',
        'Watch me.', '', 'NOW!', '', 'Is that all you\'ve got?', '', 'Mission complete.'
      ],
      Genre.thriller: [
        '', 'Something\'s wrong.', '', 'The file... it predicted this.',
        '', 'Who sent these?', 'Check the timestamp.', '', 'It\'s happening now.',
        '', 'The last recording...', '...is this one.'
      ],
      Genre.fantasy: [
        '', 'The paint... it\'s moving.', '', 'Another world, right here.',
        'They\'re erasing the magic.', '', 'One last chance.', '',
        'Pour everything into this one.', '', 'The mural lives.', ''
      ],
    };
    final genreDialogues = dialogues[genre] ?? List.filled(12, '');
    return genreDialogues[seqNum - 1];
  }

  static String _getVisualStyle(Genre genre, ToneAndManner tone) {
    final genreStyles = {
      Genre.horror: 'Desaturated, high contrast, deep shadows',
      Genre.comedy: 'Bright, saturated, warm lighting',
      Genre.drama: 'Natural lighting, cinematic color grade',
      Genre.sciFi: 'Cool blue tones, lens flares, holographic elements',
      Genre.romance: 'Soft warm tones, golden hour, dreamy bokeh',
      Genre.action: 'High contrast, dynamic angles, motion blur',
      Genre.thriller: 'Dark, unsettling, muted colors with pops of red',
      Genre.fantasy: 'Vibrant, magical particles, ethereal glow',
    };
    return genreStyles[genre] ?? 'Cinematic, professional';
  }

  static String _getMoodForScene(Genre genre, ToneAndManner tone, int index) {
    final toneModifier = tone.label.toLowerCase();
    final intensity = (index / 11 * 100).round();
    return '$toneModifier atmosphere, intensity: $intensity%';
  }

  static List<String> _getMoods(Genre genre, ToneAndManner tone) {
    return ['Calm', 'Building', 'Tense', 'Explosive', 'Reflective', 'Triumphant'];
  }
}
