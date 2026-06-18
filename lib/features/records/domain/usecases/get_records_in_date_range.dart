import '../entities/study_record.dart';
import '../repositories/record_repository.dart';

class GetRecordsInDateRange {
  final RecordRepository repository;

  GetRecordsInDateRange(this.repository);

  Future<List<StudyRecord>> call(String startDate, String endDate) async {
    return await repository.getRecordsInDateRange(startDate, endDate);
  }
}
