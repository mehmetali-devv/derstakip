import '../../domain/entities/study_record.dart';

class StudyRecordModel extends StudyRecord {
  const StudyRecordModel({
    super.id,
    required super.lessonId,
    super.lessonName,
    required super.correctCount,
    required super.incorrectCount,
    required super.date,
  });

  factory StudyRecordModel.fromMap(Map<String, dynamic> map) {
    return StudyRecordModel(
      id: map['id'] as int?,
      lessonId: map['lesson_id'] as int,
      lessonName: map['lesson_name'] as String?, // Can be read via JOIN queries
      correctCount: map['correct_count'] as int,
      incorrectCount: map['incorrect_count'] as int,
      date: map['date'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'lesson_id': lessonId,
      'correct_count': correctCount,
      'incorrect_count': incorrectCount,
      'date': date,
    };
  }
}
