import 'package:equatable/equatable.dart';

class Lesson extends Equatable {
  final int? id;
  final String name;

  const Lesson({
    this.id,
    required this.name,
  });

  @override
  List<Object?> get props => [id, name];
}
