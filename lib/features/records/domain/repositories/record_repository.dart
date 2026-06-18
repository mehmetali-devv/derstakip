import '../entities/study_record.dart';

abstract class RecordRepository {
  Future<void> addRecord(StudyRecord record);
  Future<List<StudyRecord>> getRecordsByDate(String date);
  Future<List<StudyRecord>> getRecordsInDateRange(String startDate, String endDate);
  Future<void> deleteRecord(int id);
}
