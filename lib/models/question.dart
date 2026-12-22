enum QuestionType {
  visualMemory, numberShape, relatedImage, visualAnalogy,
  missingPiece, shadow, matrix, cube, mentalRotation, readingComp,
}

class Question {
  final String id;
  final QuestionType type;
  final String text;
  final List<String> options;
  final int correctIndex;
  final int difficulty;
  final String? explanation;
  final Map<String, dynamic>? visualData;

  const Question({
    required this.id, required this.type, required this.text,
    required this.options, required this.correctIndex,
    required this.difficulty, this.explanation, this.visualData,
  });
}