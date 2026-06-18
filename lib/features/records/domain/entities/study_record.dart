import 'package:equatable/equatable.dart';

class StudyRecord extends Equatable {
  final int? id;
  final int lessonId;
  final String? lessonName; // Filled when joined with lessons table
  final int correctCount;
  final int incorrectCount;
  final String date; // YYYY-MM-DD

  const StudyRecord({
    this.id,
    required this.lessonId,
    this.lessonName,
    required this.correctCount,
    required this.incorrectCount,
    required this.date,
  });

  int get totalQuestions => correctCount + incorrectCount;
  double get accuracyRate => totalQuestions == 0 ? 0.0 : correctCount / totalQuestions;

  @override
  List<Object?> get props => [id, lessonId, lessonName, correctCount, incorrectCount, date];
}
