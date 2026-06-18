import '../entities/lesson.dart';
import '../repositories/lesson_repository.dart';

class GetLessons {
  final LessonRepository repository;

  GetLessons(this.repository);

  Future<List<Lesson>> call() async {
    return await repository.getLessons();
  }
}
