import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const BilsemApp());
}

class BilsemApp extends StatelessWidget {
  const BilsemApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BİLSEM Akademi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const QuizPage(),
    );
  }
}

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  List> _questions = [];
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedOption;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      final raw = await rootBundle.loadString('assets/questions/questions.json');
      final decoded = json.decode(raw);

      List<dynamic> list = [];
      if (decoded is List) {
        list = decoded;
      } else if (decoded is Map) {
        for (final value in decoded.values) {
          if (value is List) {
            list = value;
            break;
          }
        }
      }

      setState(() {
        _questions = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Sorular yüklenemedi: $e';
        _isLoading = false;
      });
    }
  }

  String _getText(Map<String, dynamic> q) {
    for (final key in ['question', 'soru', 'text', 'prompt', 'title', 'metin']) {
      if (q[key] != null && q[key].toString().trim().isNotEmpty) {
        return q[key].toString();
      }
    }
    return 'Soru metni bulunamadı';
  }

  String? _getCategory(Map<String, dynamic> q) {
    for (final key in ['category', 'kategori', 'type', 'tur', 'topic', 'konu']) {
      if (q[key] != null && q[key].toString().trim().isNotEmpty) {
        return q[key].toString();
      }
    }
    return null;
  }

  List<String> _getOptions(Map<String, dynamic> q) {
    for (final key in ['options', 'secenekler', 'siklar', 'choices', 'answers']) {
      final val = q[key];
      if (val is List) {
        return val.map((e) => e.toString()).toList();
      } else if (val is Map) {
        return val.entries.map((e) => '${e.key}) ${e.value}').toList();
      }
    }
    return [];
  }

  int _getCorrectIndex(Map<String, dynamic> q, List<String> options) {
    for (final key in [
      'correctIndex', 'dogruIndex', 'answerIndex',
      'correctAnswer', 'dogruCevap', 'answer', 'cevap', 'correct'
    ]) {
      final val = q[key];
      if (val == null) continue;
      if (val is int) return val;
      final str = val.toString().trim();
      final parsedInt = int.tryParse(str);
      if (parsedInt != null) return parsedInt;

      const letters = ['A', 'B', 'C', 'D', 'E'];
      final letterIdx = letters.indexOf(str.toUpperCase());
      if (letterIdx != -1) return letterIdx;

      final exactIdx = options.indexWhere((o) => o.trim() == str);
      if (exactIdx != -1) return exactIdx;
    }
    return 0;
  }

  String? _getExplanation(Map<String, dynamic> q) {
    for (final key in ['explanation', 'aciklama', 'cozum', 'solution']) {
      if (q[key] != null && q[key].toString().trim().isNotEmpty) {
        return q[key].toString();
      }
    }
    return null;
  }

  void _selectOption(int index, int correctIndex) {
    if (_selectedOption != null) return;
    setState(() {
      _selectedOption = index;
      if (index == correctIndex) _score++;
    });
  }

  void _nextQuestion() {
    setState(() {
      _currentIndex++;
      _selectedOption = null;
    });
  }

  void _restart() {
    setState(() {
      _currentIndex = 0;
      _score = 0;
      _selectedOption = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null || _questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('BİLSEM Akademi')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(_error ?? 'Soru listesi boş görünüyor.', textAlign: TextAlign.center),
          ),
        ),
      );
    }

    if (_currentIndex >= _questions.length) {
      return Scaffold(
        appBar: AppBar(title: const Text('Sonuç')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.emoji_events, size: 80, color: Colors.amber),
                const SizedBox(height: 16),
                Text(
                  'Tebrikler!',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  '${_questions.length} sorudan $_score doğru yaptın.',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _restart,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tekrar Çöz'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final q = _questions[_currentIndex];
    final questionText = _getText(q);
    final category = _getCategory(q);
    final options = _getOptions(q);
    final correctIndex = _getCorrectIndex(q, options);
    final explanation = _getExplanation(q);

    return Scaffold(
      appBar: AppBar(
        title: Text('Soru ${_currentIndex + 1} / ${_questions.length}'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                'Puan: $_score',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(value: (_currentIndex + 1) / _questions.length),
            const SizedBox(height: 16),
            if (category != null) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Chip(label: Text(category)),
              ),
              const SizedBox(height: 8),
            ],
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  questionText,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            const SizedBox(height: 20),
            ...List.generate(options.length, (i) {
              Color? bgColor;
              if (_selectedOption != null) {
                if (i == correctIndex) {
                  bgColor = Colors.green.shade100;
                } else if (i == _selectedOption) {
                  bgColor = Colors.red.shade100;
                }
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: bgColor,
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                    alignment: Alignment.centerLeft,
                  ),
                  onPressed: () => _selectOption(i, correctIndex),
                  child: Text(
                    options[i],
                    style: const TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                ),
              );
            }),
            if (_selectedOption != null && explanation != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('Açıklama: $explanation'),
              ),
            ],
            if (_selectedOption != null) ...[
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _nextQuestion,
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                child: Text(_currentIndex + 1 == _questions.length ? 'Sonucu Gör' : 'Sonraki Soru'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
