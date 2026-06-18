import '../../domain/entities/lesson.dart';
import '../../domain/repositories/lesson_repository.dart';
import '../datasources/lesson_local_datasource.dart';
import '../models/lesson_model.dart';

class LessonRepositoryImpl implements LessonRepository {
  final LessonLocalDataSource localDataSource;

  LessonRepositoryImpl({required this.localDataSource});

  @override
  Future<List<Lesson>> getLessons() async {
    return await localDataSource.getLessons();
  }

  @override
  Future<void> addLesson(Lesson lesson) async {
    final lessonModel = LessonModel(
      id: lesson.id,
      name: lesson.name,
    );
    await localDataSource.addLesson(lessonModel);
  }

  @override
  Future<void> deleteLesson(int id) async {
    await localDataSource.deleteLesson(id);
  }
}
