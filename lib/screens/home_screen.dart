import 'package:flutter/material.dart';
import '../data/question_generator.dart';
import '../engine/adaptive_engine.dart';
import '../models/question.dart';
import 'quiz_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _engine = AdaptiveEngine();
  final _generator = QuestionGenerator();
  late List<Question> _all;

  @override
  void initState() {
    super.initState();
    _all = _generator.generateAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BİLSEM Hazırlık')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text('Uyarlanabilir Motor',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('Soru havuzu: ${_all.length}'),
                    Text('Zorluk: ${_engine.currentDifficulty}/3'),
                    Text('Tahmini puan: ${_engine.estimatedScore.toStringAsFixed(0)}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () async {
                final qs = _engine.getNextQuestions(_all, 10);
                await Navigator.push(context, MaterialPageRoute(
                  builder: (_) => QuizScreen(questions: qs, engine: _engine),
                ));
                setState(() {});
              },
              icon: const Icon(Icons.play_arrow),
              label: const Text('10 Soruluk Test Başlat'),
            ),
          ],
        ),
      ),
    );
  }
}