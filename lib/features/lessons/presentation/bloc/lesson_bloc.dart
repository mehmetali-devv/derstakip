import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/lesson.dart';
import '../../domain/usecases/get_lessons.dart';
import '../../domain/usecases/add_lesson.dart';
import '../../domain/usecases/delete_lesson.dart';
import 'lesson_event.dart';
import 'lesson_state.dart';

class LessonBloc extends Bloc<LessonEvent, LessonState> {
  final GetLessons getLessons;
  final AddLesson addLesson;
  final DeleteLesson deleteLesson;

  LessonBloc({
    required this.getLessons,
    required this.addLesson,
    required this.deleteLesson,
  }) : super(LessonInitial()) {
    on<LoadLessonsEvent>((event, emit) async {
      emit(LessonLoading());
      try {
        final lessons = await getLessons();
        emit(LessonsLoaded(lessons));
      } catch (e) {
        emit(LessonError(e.toString()));
      }
    });

    on<AddLessonEvent>((event, emit) async {
      try {
        if (event.name.trim().isEmpty) {
          emit(const LessonError('Ders adı boş olamaz.'));
          return;
        }
        await addLesson(Lesson(name: event.name.trim()));
        final lessons = await getLessons();
        emit(LessonsLoaded(lessons));
      } catch (e) {
        // Handle SQLite unique constraint error or general database errors
        if (e.toString().contains('UNIQUE constraint failed')) {
          emit(const LessonError('Bu ders zaten ekli!'));
        } else {
          emit(LessonError(e.toString()));
        }
      }
    });

    on<DeleteLessonEvent>((event, emit) async {
      try {
        await deleteLesson(event.id);
        final lessons = await getLessons();
        emit(LessonsLoaded(lessons));
      } catch (e) {
        emit(LessonError(e.toString()));
      }
    });
  }
}
