import '../repositories/record_repository.dart';

class DeleteRecord {
  final RecordRepository repository;

  DeleteRecord(this.repository);

  Future<void> call(int id) async {
    return await repository.deleteRecord(id);
  }
}
