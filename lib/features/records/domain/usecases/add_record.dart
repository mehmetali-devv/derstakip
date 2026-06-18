import '../entities/study_record.dart';
import '../repositories/record_repository.dart';

class AddRecord {
  final RecordRepository repository;

  AddRecord(this.repository);

  Future<void> call(StudyRecord record) async {
    return await repository.addRecord(record);
  }
}
