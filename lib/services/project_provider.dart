import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../services/synopsis_service.dart';

class ProjectProvider extends ChangeNotifier {
  ShortsProject _project = ShortsProject();
  int _currentStep = 0;
  bool _isGenerating = false;
  String _generatingMessage = '';

  ShortsProject get project => _project;
  int get currentStep => _currentStep;
  bool get isGenerating => _isGenerating;
  String get generatingMessage => _generatingMessage;

  // ─── Navigation ───
  void setStep(int step) {
    _currentStep = step;
    notifyListeners();
  }

  void nextStep() {
    if (_currentStep < 4) {
      _currentStep++;
      notifyListeners();
    }
  }

  void previousStep() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  // ─── Genre & Tone ───
  void setGenre(Genre genre) {
    _project.genre = genre;
    notifyListeners();
  }

  void setTone(ToneAndManner tone) {
    _project.tone = tone;
    notifyListeners();
  }

  // ─── Storyline ───
  void setStoryline(String storyline) {
    _project.storyline = storyline;
    notifyListeners();
  }

  void setTitle(String title) {
    _project.title = title;
    notifyListeners();
  }

  // ─── Subtitle Languages ───
  void toggleSubtitleLanguage(SubtitleLanguage lang) {
    if (_project.subtitleLanguages.contains(lang)) {
      if (_project.subtitleLanguages.length > 1) {
        _project.subtitleLanguages.remove(lang);
      }
    } else {
      _project.subtitleLanguages.add(lang);
    }
    notifyListeners();
  }

  // ─── Synopsis Generation ───
  Future<void> generateSynopsis() async {
    if (_project.genre == null || _project.tone == null || _project.storyline.isEmpty) return;

    _isGenerating = true;
    _generatingMessage = 'Analyzing storyline...';
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));
    _generatingMessage = 'Crafting synopsis with ${_project.tone!.label} tone...';
    notifyListeners();

    try {
      final synopsis = await SynopsisService.generateSynopsis(
        genre: _project.genre!,
        tone: _project.tone!,
        storyline: _project.storyline,
      );

      _project.synopsis = synopsis;
      _project.status = ProjectStatus.synopsisGenerated;
      _isGenerating = false;
      _generatingMessage = '';
      notifyListeners();
    } catch (e) {
      _isGenerating = false;
      _generatingMessage = '';
      notifyListeners();
    }
  }

  // ─── Synopsis Edit ───
  void updateSynopsis(String synopsis) {
    _project.synopsis = synopsis;
    notifyListeners();
  }

  // ─── Sequence Generation ───
  Future<void> generateSequences() async {
    _isGenerating = true;
    _generatingMessage = 'Breaking down into 12 sequences...';
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));
    _generatingMessage = 'Crafting visual prompts for 9:16 format...';
    notifyListeners();

    try {
      final sequences = await SynopsisService.generateSequences(
        synopsis: _project.synopsis,
        genre: _project.genre!,
        tone: _project.tone!,
        languages: _project.subtitleLanguages,
      );

      _project.sequences = sequences;
      _project.status = ProjectStatus.sequencesReady;
      _isGenerating = false;
      _generatingMessage = '';
      notifyListeners();
    } catch (e) {
      _isGenerating = false;
      _generatingMessage = '';
      notifyListeners();
    }
  }

  // ─── Sequence Edit ───
  void updateSequence(int index, Sequence sequence) {
    if (index >= 0 && index < _project.sequences.length) {
      _project.sequences[index] = sequence;
      notifyListeners();
    }
  }

  // ─── Generate Videos (simulate) ───
  Future<void> generateAllVideos() async {
    _project.status = ProjectStatus.generating;
    _isGenerating = true;
    notifyListeners();

    for (int i = 0; i < _project.sequences.length; i++) {
      _generatingMessage = 'Generating video ${i + 1}/12...';
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 1200));
      _project.sequences[i] = _project.sequences[i].copyWith(isGenerated: true);
      notifyListeners();
    }

    _project.status = ProjectStatus.completed;
    _isGenerating = false;
    _generatingMessage = '';
    notifyListeners();
  }

  // ─── Reset ───
  void resetProject() {
    _project = ShortsProject();
    _currentStep = 0;
    _isGenerating = false;
    _generatingMessage = '';
    notifyListeners();
  }
}
