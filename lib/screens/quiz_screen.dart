import 'package:flutter/material.dart';
import '../models/question.dart';
import '../engine/adaptive_engine.dart';
import '../services/tts_service.dart';

class QuizScreen extends StatefulWidget {
  final List<Question> questions;
  final AdaptiveEngine engine;
  const QuizScreen({super.key, required this.questions, required this.engine});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int? _selected;
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    _speak();
  }

  void _speak() {
    final q = widget.questions[_index];
    TtsService.speakQuestion(q.text, q.options);
  }

  void _submit() {
    if (_selected == null) return;
    final q = widget.questions[_index];
    final correct = _selected == q.correctIndex;
    widget.engine.recordAnswer(q, correct);
    setState(() => _answered = true);
    if (!correct && q.explanation != null) {
      TtsService.speak('Açıklama: ${q.explanation}');
    }
  }

  void _next() {
    TtsService.stop();
    if (_index < widget.questions.length - 1) {
      setState(() {
        _index++;
        _selected = null;
        _answered = false;
      });
      _speak();
    } else {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    TtsService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.questions[_index];
    return Scaffold(
      appBar: AppBar(title: Text('Soru ${_index + 1}/${widget.questions.length}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Chip(label: Text('Tip: ${q.type.name} · Zorluk: ${q.difficulty}')),
            const SizedBox(height: 12),
            Text(q.text, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 16),
            ...List.generate(q.options.length, (i) {
              Color? color;
              if (_answered) {
                if (i == q.correctIndex) color = Colors.green.shade100;
                else if (i == _selected) color = Colors.red.shade100;
              }
              return Card(
                color: color,
                child: ListTile(
                  title: Text(q.options[i]),
                  onTap: _answered ? null : () => setState(() => _selected = i),
                  leading: Radio<int>(
                    value: i,
                    groupValue: _selected,
                    onChanged: _answered ? null : (v) => setState(() => _selected = v),
                  ),
                ),
              );
            }),
            if (_answered && q.explanation != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('Açıklama: ${q.explanation}'),
              ),
            ],
            const Spacer(),
            ElevatedButton(
              onPressed: _answered ? _next : _submit,
              child: Text(_answered ? 'Sonraki' : 'Cevapla'),
            ),
          ],
        ),
      ),
    );
  }
}