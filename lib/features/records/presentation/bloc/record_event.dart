import 'package:equatable/equatable.dart';
import '../../domain/entities/study_record.dart';

abstract class RecordEvent extends Equatable {
  const RecordEvent();

  @override
  List<Object?> get props => [];
}

class LoadTodayRecordsEvent extends RecordEvent {
  final String date;

  const LoadTodayRecordsEvent(this.date);

  @override
  List<Object?> get props => [date];
}

class AddRecordEvent extends RecordEvent {
  final StudyRecord record;
  final String todayDate;

  const AddRecordEvent({required this.record, required this.todayDate});

  @override
  List<Object?> get props => [record, todayDate];
}

class DeleteRecordEvent extends RecordEvent {
  final int id;
  final String todayDate;

  const DeleteRecordEvent({required this.id, required this.todayDate});

  @override
  List<Object?> get props => [id, todayDate];
}

class LoadWeeklyRecordsEvent extends RecordEvent {
  final String startDate;
  final String endDate;

  const LoadWeeklyRecordsEvent({required this.startDate, required this.endDate});

  @override
  List<Object?> get props => [startDate, endDate];
}
