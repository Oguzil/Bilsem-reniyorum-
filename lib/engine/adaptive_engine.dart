import 'dart:math';
import '../models/question.dart';

class AdaptiveEngine {
  final Map<String, double> _typeAccuracy = {};
  final Map<String, int> _typeAttempts = {};
  final Set<String> _wrongIds = {};
  int _consecutiveCorrect = 0;
  int _consecutiveWrong = 0;
  int _currentDifficulty = 1;

  List<Question> getNextQuestions(List<Question> all, int count) {
    final weakTypes = _typeAccuracy.entries
        .where((e) => e.value < 0.6)
        .map((e) => e.key)
        .toList();

    final candidates = all.where((q) {
      if (weakTypes.contains(q.type.name)) return true;
      return (q.difficulty - _currentDifficulty).abs() <= 1;
    }).toList();

    // Fisher-Yates ile karıştır
    final rand = Random();
    for (int i = candidates.length - 1; i > 0; i--) {
      final j = rand.nextInt(i + 1);
      final t = candidates[i];
      candidates[i] = candidates[j];
      candidates[j] = t;
    }

    final selected = <Question>[];
    final usedIds = <String>{};
    for (final q in candidates) {
      if (selected.length >= count) break;
      if (usedIds.add(q.id)) selected.add(q);
    }

    // Yeterli değilse havuzdan rastgele tamamla
    if (selected.length < count) {
      final remaining = all.where((q) => !usedIds.contains(q.id)).toList();
      for (int i = remaining.length - 1; i > 0; i--) {
        final j = rand.nextInt(i + 1);
        final t = remaining[i];
        remaining[i] = remaining[j];
        remaining[j] = t;
      }
      for (final q in remaining) {
        if (selected.length >= count) break;
        if (usedIds.add(q.id)) selected.add(q);
      }
    }

    return selected;
  }

  void recordAnswer(Question q, bool correct) {
    final key = q.type.name;
    _typeAttempts[key] = (_typeAttempts[key] ?? 0) + 1;
    final prev = _typeAccuracy[key] ?? 0.5;
    final total = _typeAttempts[key]!;
    _typeAccuracy[key] = ((prev * (total - 1)) + (correct ? 1 : 0)) / total;

    if (correct) {
      _consecutiveCorrect++;
      _consecutiveWrong = 0;
      if (_consecutiveCorrect >= 3 && _currentDifficulty < 3) {
        _currentDifficulty++;
        _consecutiveCorrect = 0;
      }
    } else {
      _consecutiveWrong++;
      _consecutiveCorrect = 0;
      if (_consecutiveWrong >= 2 && _currentDifficulty > 1) {
        _currentDifficulty--;
        _consecutiveWrong = 0;
      }
      _wrongIds.add(q.id);
    }
  }

  Map<String, double> get typeAccuracy => Map.unmodifiable(_typeAccuracy);
  int get currentDifficulty => _currentDifficulty;

  double get estimatedScore {
    if (_typeAccuracy.isEmpty) return 0;
    final avg = _typeAccuracy.values.reduce((a, b) => a + b) / _typeAccuracy.length;
    return (avg * 100).clamp(0, 100);
  }
}