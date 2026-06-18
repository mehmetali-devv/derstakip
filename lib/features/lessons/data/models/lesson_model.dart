import '../../domain/entities/lesson.dart';

class LessonModel extends Lesson {
  const LessonModel({
    super.id,
    required super.name,
  });

  factory LessonModel.fromMap(Map<String, dynamic> map) {
    return LessonModel(
      id: map['id'] as int?,
      name: map['name'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
    };
  }
}
