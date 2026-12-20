enum MaterialStatus { notStarted, inProgress, notMastered, mastered }

class SubtopicLearningContent {
  const SubtopicLearningContent({
    required this.heading,
    required this.paragraphs,
    required this.example,
    required this.keyPoints,
  });

  final String heading;
  final List<String> paragraphs;
  final String example;
  final List<String> keyPoints;
}

class LearningMaterial {
  const LearningMaterial({
    required this.subject,
    required this.title,
    required this.subtopics,
    required this.overviewHeading,
    required this.overview,
    required this.keyPoints,
    this.subtopicContents = const [],
  });

  final String subject;
  final String title;
  final List<String> subtopics;
  final String overviewHeading;
  final String overview;
  final List<String> keyPoints;
  final List<SubtopicLearningContent> subtopicContents;
}
