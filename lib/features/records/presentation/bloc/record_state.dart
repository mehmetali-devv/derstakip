import 'package:equatable/equatable.dart';
import '../../domain/entities/study_record.dart';

class RecordState extends Equatable {
  final bool isTodayLoading;
  final bool isWeeklyLoading;
  final List<StudyRecord> todayRecords;
  final List<StudyRecord> weeklyRecords;
  final String? error;
  final bool actionSuccess;

  const RecordState({
    this.isTodayLoading = false,
    this.isWeeklyLoading = false,
    this.todayRecords = const [],
    this.weeklyRecords = const [],
    this.error,
    this.actionSuccess = false,
  });

  RecordState copyWith({
    bool? isTodayLoading,
    bool? isWeeklyLoading,
    List<StudyRecord>? todayRecords,
    List<StudyRecord>? weeklyRecords,
    String? error,
    bool? actionSuccess,
  }) {
    return RecordState(
      isTodayLoading: isTodayLoading ?? this.isTodayLoading,
      isWeeklyLoading: isWeeklyLoading ?? this.isWeeklyLoading,
      todayRecords: todayRecords ?? this.todayRecords,
      weeklyRecords: weeklyRecords ?? this.weeklyRecords,
      error: error,
      actionSuccess: actionSuccess ?? false,
    );
  }

  int get todayTotalCorrect => todayRecords.fold(0, (sum, r) => sum + r.correctCount);
  int get todayTotalIncorrect => todayRecords.fold(0, (sum, r) => sum + r.incorrectCount);
  int get todayTotalQuestions => todayTotalCorrect + todayTotalIncorrect;
  double get todayAccuracy => todayTotalQuestions == 0 ? 0.0 : todayTotalCorrect / todayTotalQuestions;

  @override
  List<Object?> get props => [
        isTodayLoading,
        isWeeklyLoading,
        todayRecords,
        weeklyRecords,
        error,
        actionSuccess,
      ];
}
