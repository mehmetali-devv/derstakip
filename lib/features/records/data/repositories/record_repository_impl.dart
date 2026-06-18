import '../../domain/entities/study_record.dart';
import '../../domain/repositories/record_repository.dart';
import '../datasources/record_local_datasource.dart';
import '../models/study_record_model.dart';

class RecordRepositoryImpl implements RecordRepository {
  final RecordLocalDataSource localDataSource;

  RecordRepositoryImpl({required this.localDataSource});

  @override
  Future<void> addRecord(StudyRecord record) async {
    final recordModel = StudyRecordModel(
      id: record.id,
      lessonId: record.lessonId,
      correctCount: record.correctCount,
      incorrectCount: record.incorrectCount,
      date: record.date,
    );
    await localDataSource.addRecord(recordModel);
  }

  @override
  Future<List<StudyRecord>> getRecordsByDate(String date) async {
    return await localDataSource.getRecordsByDate(date);
  }

  @override
  Future<List<StudyRecord>> getRecordsInDateRange(String startDate, String endDate) async {
    return await localDataSource.getRecordsInDateRange(startDate, endDate);
  }

  @override
  Future<void> deleteRecord(int id) async {
    await localDataSource.deleteRecord(id);
  }
}
