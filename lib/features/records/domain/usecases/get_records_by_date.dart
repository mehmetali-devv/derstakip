import '../entities/study_record.dart';
import '../repositories/record_repository.dart';

class GetRecordsByDate {
  final RecordRepository repository;

  GetRecordsByDate(this.repository);

  Future<List<StudyRecord>> call(String date) async {
    return await repository.getRecordsByDate(date);
  }
}
