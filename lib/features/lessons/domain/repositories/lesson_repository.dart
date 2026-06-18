import '../entities/lesson.dart';

abstract class LessonRepository {
  Future<List<Lesson>> getLessons();
  Future<void> addLesson(Lesson lesson);
  Future<void> deleteLesson(int id);
}
