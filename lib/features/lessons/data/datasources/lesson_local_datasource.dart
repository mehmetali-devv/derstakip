import '../../../../core/database/hive_helper.dart';
import '../models/lesson_model.dart';

abstract class LessonLocalDataSource {
  Future<List<LessonModel>> getLessons();
  Future<void> addLesson(LessonModel lesson);
  Future<void> deleteLesson(int id);
}

class LessonLocalDataSourceImpl implements LessonLocalDataSource {
  final HiveHelper hiveHelper;

  LessonLocalDataSourceImpl({required this.hiveHelper});

  @override
  Future<List<LessonModel>> getLessons() async {
    final box = hiveHelper.lessonsBox;
    final List<LessonModel> lessons = [];
    
    for (var key in box.keys) {
      final map = Map<String, dynamic>.from(box.get(key));
      lessons.add(LessonModel.fromMap({
        'id': key as int,
        'name': map['name'] as String,
      }));
    }
    
    // Sort alphabetically by name
    lessons.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return lessons;
  }

  @override
  Future<void> addLesson(LessonModel lesson) async {
    final box = hiveHelper.lessonsBox;
    
    // Check UNIQUE constraint
    final nameLower = lesson.name.toLowerCase();
    for (var val in box.values) {
      final map = Map<String, dynamic>.from(val);
      if (map['name'].toString().toLowerCase() == nameLower) {
        throw Exception('UNIQUE constraint failed: Bu ders zaten ekli!');
      }
    }
    
    final id = hiveHelper.getNextId(box);
    final lessonModel = LessonModel(id: id, name: lesson.name);
    
    await box.put(id, lessonModel.toMap());
  }

  @override
  Future<void> deleteLesson(int id) async {
    final lessonsBox = hiveHelper.lessonsBox;
    await lessonsBox.delete(id);
    
    // Cascade delete associated study records from recordsBox
    final recordsBox = hiveHelper.recordsBox;
    final List<dynamic> keysToDelete = [];
    
    for (var key in recordsBox.keys) {
      final map = Map<String, dynamic>.from(recordsBox.get(key));
      if (map['lesson_id'] == id) {
        keysToDelete.add(key);
      }
    }
    
    if (keysToDelete.isNotEmpty) {
      await recordsBox.deleteAll(keysToDelete);
    }
  }
}
