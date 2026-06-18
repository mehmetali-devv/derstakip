import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/database/hive_helper.dart';
import 'core/theme/app_theme.dart';
import 'injection_container.dart' as di;
import 'features/lessons/presentation/bloc/lesson_bloc.dart';
import 'features/records/presentation/bloc/record_bloc.dart';
import 'presentation/pages/home_navigation_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await HiveHelper.instance.init();
  
  // Initialize dependency injection
  await di.init();
  
  // Initialize Turkish date formatting support for weekly reports
  await initializeDateFormatting('tr_TR', null);
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LessonBloc>(
          create: (context) => di.sl<LessonBloc>(),
        ),
        BlocProvider<RecordBloc>(
          create: (context) => di.sl<RecordBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'Ders Takip Uygulaması',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const HomeNavigationShell(),
      ),
    );
  }
}
