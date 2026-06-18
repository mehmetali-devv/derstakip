import 'package:get_it/get_it.dart';
import 'core/database/hive_helper.dart';

// Lessons Feature
import 'features/lessons/data/datasources/lesson_local_datasource.dart';
import 'features/lessons/data/repositories/lesson_repository_impl.dart';
import 'features/lessons/domain/repositories/lesson_repository.dart';
import 'features/lessons/domain/usecases/add_lesson.dart';
import 'features/lessons/domain/usecases/delete_lesson.dart';
import 'features/lessons/domain/usecases/get_lessons.dart';
import 'features/lessons/presentation/bloc/lesson_bloc.dart';

// Records Feature
import 'features/records/data/datasources/record_local_datasource.dart';
import 'features/records/data/repositories/record_repository_impl.dart';
import 'features/records/domain/repositories/record_repository.dart';
import 'features/records/domain/usecases/add_record.dart';
import 'features/records/domain/usecases/delete_record.dart';
import 'features/records/domain/usecases/get_records_by_date.dart';
import 'features/records/domain/usecases/get_records_in_date_range.dart';
import 'features/records/presentation/bloc/record_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! Core
  final hiveHelper = HiveHelper.instance;
  sl.registerLazySingleton(() => hiveHelper);

  //! Features - Lessons
  // Blocs
  sl.registerFactory(() => LessonBloc(
        getLessons: sl(),
        addLesson: sl(),
        deleteLesson: sl(),
      ));

  // Use cases
  sl.registerLazySingleton(() => GetLessons(sl()));
  sl.registerLazySingleton(() => AddLesson(sl()));
  sl.registerLazySingleton(() => DeleteLesson(sl()));

  // Repository
  sl.registerLazySingleton<LessonRepository>(
    () => LessonRepositoryImpl(localDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<LessonLocalDataSource>(
    () => LessonLocalDataSourceImpl(hiveHelper: sl()),
  );

  //! Features - Records
  // Blocs
  sl.registerFactory(() => RecordBloc(
        addRecord: sl(),
        getRecordsByDate: sl(),
        getRecordsInDateRange: sl(),
        deleteRecord: sl(),
      ));

  // Use cases
  sl.registerLazySingleton(() => AddRecord(sl()));
  sl.registerLazySingleton(() => GetRecordsByDate(sl()));
  sl.registerLazySingleton(() => GetRecordsInDateRange(sl()));
  sl.registerLazySingleton(() => DeleteRecord(sl()));

  // Repository
  sl.registerLazySingleton<RecordRepository>(
    () => RecordRepositoryImpl(localDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<RecordLocalDataSource>(
    () => RecordLocalDataSourceImpl(hiveHelper: sl()),
  );
}
