import 'package:equatable/equatable.dart';

abstract class LessonEvent extends Equatable {
  const LessonEvent();

  @override
  List<Object?> get props => [];
}

class LoadLessonsEvent extends LessonEvent {}

class AddLessonEvent extends LessonEvent {
  final String name;

  const AddLessonEvent(this.name);

  @override
  List<Object?> get props => [name];
}

class DeleteLessonEvent extends LessonEvent {
  final int id;

  const DeleteLessonEvent(this.id);

  @override
  List<Object?> get props => [id];
}
