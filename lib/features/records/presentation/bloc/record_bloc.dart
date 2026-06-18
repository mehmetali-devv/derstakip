import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/add_record.dart';
import '../../domain/usecases/get_records_by_date.dart';
import '../../domain/usecases/get_records_in_date_range.dart';
import '../../domain/usecases/delete_record.dart';
import 'record_event.dart';
import 'record_state.dart';

class RecordBloc extends Bloc<RecordEvent, RecordState> {
  final AddRecord addRecord;
  final GetRecordsByDate getRecordsByDate;
  final GetRecordsInDateRange getRecordsInDateRange;
  final DeleteRecord deleteRecord;

  RecordBloc({
    required this.addRecord,
    required this.getRecordsByDate,
    required this.getRecordsInDateRange,
    required this.deleteRecord,
  }) : super(const RecordState()) {
    on<LoadTodayRecordsEvent>((event, emit) async {
      emit(state.copyWith(isTodayLoading: true, error: null));
      try {
        final records = await getRecordsByDate(event.date);
        emit(state.copyWith(
          isTodayLoading: false,
          todayRecords: records,
        ));
      } catch (e) {
        emit(state.copyWith(isTodayLoading: false, error: e.toString()));
      }
    });

    on<AddRecordEvent>((event, emit) async {
      emit(state.copyWith(isTodayLoading: true, error: null));
      try {
        await addRecord(event.record);
        // Refresh today's records
        final records = await getRecordsByDate(event.todayDate);
        emit(state.copyWith(
          isTodayLoading: false,
          todayRecords: records,
          actionSuccess: true,
        ));
      } catch (e) {
        emit(state.copyWith(isTodayLoading: false, error: e.toString()));
      }
    });

    on<DeleteRecordEvent>((event, emit) async {
      emit(state.copyWith(isTodayLoading: true, error: null));
      try {
        await deleteRecord(event.id);
        // Refresh today's records
        final records = await getRecordsByDate(event.todayDate);
        emit(state.copyWith(
          isTodayLoading: false,
          todayRecords: records,
        ));
      } catch (e) {
        emit(state.copyWith(isTodayLoading: false, error: e.toString()));
      }
    });

    on<LoadWeeklyRecordsEvent>((event, emit) async {
      emit(state.copyWith(isWeeklyLoading: true, error: null));
      try {
        final records = await getRecordsInDateRange(event.startDate, event.endDate);
        emit(state.copyWith(
          isWeeklyLoading: false,
          weeklyRecords: records,
        ));
      } catch (e) {
        emit(state.copyWith(isWeeklyLoading: false, error: e.toString()));
      }
    });
  }
}
