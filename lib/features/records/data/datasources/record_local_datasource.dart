import '../../../../core/database/hive_helper.dart';
import '../models/study_record_model.dart';

abstract class RecordLocalDataSource {
  Future<void> addRecord(StudyRecordModel record);
  Future<List<StudyRecordModel>> getRecordsByDate(String date);
  Future<List<StudyRecordModel>> getRecordsInDateRange(String startDate, String endDate);
  Future<void> deleteRecord(int id);
}

class RecordLocalDataSourceImpl implements RecordLocalDataSource {
  final HiveHelper hiveHelper;

  RecordLocalDataSourceImpl({required this.hiveHelper});

  @override
  Future<void> addRecord(StudyRecordModel record) async {
    final box = hiveHelper.recordsBox;
    final id = hiveHelper.getNextId(box);
    
    final recordModel = StudyRecordModel(
      id: id,
      lessonId: record.lessonId,
      correctCount: record.correctCount,
      incorrectCount: record.incorrectCount,
      date: record.date,
    );
    
    await box.put(id, recordModel.toMap());
  }

  @override
  Future<List<StudyRecordModel>> getRecordsByDate(String date) async {
    final recordsBox = hiveHelper.recordsBox;
    final lessonsBox = hiveHelper.lessonsBox;
    
    final List<StudyRecordModel> records = [];
    
    for (var key in recordsBox.keys) {
      final map = Map<String, dynamic>.from(recordsBox.get(key));
      if (map['date'] == date) {
        final lessonId = map['lesson_id'] as int;
        
        // Resolve lesson name (simulating a SQL JOIN)
        String lessonName = 'Bilinmeyen Ders';
        final lessonMap = lessonsBox.get(lessonId);
        if (lessonMap != null) {
          lessonName = Map<String, dynamic>.from(lessonMap)['name'] as String;
        }
        
        records.add(StudyRecordModel.fromMap({
          'id': key as int,
          'lesson_id': lessonId,
          'lesson_name': lessonName,
          'correct_count': map['correct_count'] as int,
          'incorrect_count': map['incorrect_count'] as int,
          'date': map['date'] as String,
        }));
      }
    }
    
    // Sort by ID descending
    records.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
    return records;
  }

  @override
  Future<List<StudyRecordModel>> getRecordsInDateRange(String startDate, String endDate) async {
    final recordsBox = hiveHelper.recordsBox;
    final lessonsBox = hiveHelper.lessonsBox;
    
    final List<StudyRecordModel> records = [];
    
    for (var key in recordsBox.keys) {
      final map = Map<String, dynamic>.from(recordsBox.get(key));
      final recordDate = map['date'] as String;
      
      // Compare YYYY-MM-DD date strings alphabetically
      if (recordDate.compareTo(startDate) >= 0 && recordDate.compareTo(endDate) <= 0) {
        final lessonId = map['lesson_id'] as int;
        
        // Resolve lesson name (simulating a SQL JOIN)
        String lessonName = 'Bilinmeyen Ders';
        final lessonMap = lessonsBox.get(lessonId);
        if (lessonMap != null) {
          lessonName = Map<String, dynamic>.from(lessonMap)['name'] as String;
        }
        
        records.add(StudyRecordModel.fromMap({
          'id': key as int,
          'lesson_id': lessonId,
          'lesson_name': lessonName,
          'correct_count': map['correct_count'] as int,
          'incorrect_count': map['incorrect_count'] as int,
          'date': recordDate,
        }));
      }
    }
    
    // Sort by date ascending
    records.sort((a, b) => a.date.compareTo(b.date));
    return records;
  }

  @override
  Future<void> deleteRecord(int id) async {
    final box = hiveHelper.recordsBox;
    await box.delete(id);
  }
}
