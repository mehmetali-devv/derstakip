import '../repositories/lesson_repository.dart';

class DeleteLesson {
  final LessonRepository repository;

  DeleteLesson(this.repository);

  Future<void> call(int id) async {
    return await repository.deleteLesson(id);
  }
}
