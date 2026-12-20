enum QuestionDifficulty { easy, medium, hard }

class EvaluationQuestion {
  const EvaluationQuestion({
    required this.subtopicIndex,
    required this.prompt,
    required this.options,
    required this.correctOption,
    required this.explanation,
    this.difficulty = QuestionDifficulty.medium,
  });

  final int subtopicIndex;
  final String prompt;
  final List<String> options;
  final int correctOption;
  final String explanation;
  final QuestionDifficulty difficulty;
}

class RemedialQuestion extends EvaluationQuestion {
  const RemedialQuestion({
    required super.subtopicIndex,
    required super.prompt,
    required super.options,
    required super.correctOption,
    required super.explanation,
  });
}
