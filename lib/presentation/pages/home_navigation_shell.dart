import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/colors.dart';
import '../../features/lessons/presentation/bloc/lesson_bloc.dart';
import '../../features/lessons/presentation/bloc/lesson_event.dart';
import '../../features/lessons/presentation/pages/lessons_page.dart';
import '../../features/records/presentation/bloc/record_bloc.dart';
import '../../features/records/presentation/bloc/record_event.dart';
import '../../features/records/presentation/pages/dashboard_page.dart';
import '../../features/records/presentation/pages/reports_page.dart';

class HomeNavigationShell extends StatefulWidget {
  const HomeNavigationShell({super.key});

  @override
  State<HomeNavigationShell> createState() => _HomeNavigationShellState();
}

class _HomeNavigationShellState extends State<HomeNavigationShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const DashboardPage(),
    const ReportsPage(),
    const LessonsPage(),
  ];

  @override
  void initState() {
    super.initState();
    // Load initial data when navigation shell starts
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);
    context.read<LessonBloc>().add(LoadLessonsEvent());
    context.read<RecordBloc>().add(LoadTodayRecordsEvent(todayStr));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 15,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          child: NavigationBar(
            backgroundColor: Colors.white,
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() {
                _currentIndex = index;
              });
              // Refresh records when switching back to dashboard or reports
              if (index == 0) {
                final todayStr = DateTime.now().toIso8601String().substring(0, 10);
                context.read<RecordBloc>().add(LoadTodayRecordsEvent(todayStr));
              } else if (index == 1) {
                // Trigger reload for weekly stats (last 7 days including today)
                final now = DateTime.now();
                final endOfWeek = now.toIso8601String().substring(0, 10);
                final startOfWeek = now.subtract(const Duration(days: 6)).toIso8601String().substring(0, 10);
                context.read<RecordBloc>().add(LoadWeeklyRecordsEvent(
                      startDate: startOfWeek,
                      endDate: endOfWeek,
                    ));
              }
            },
            indicatorColor: AppColors.primaryLight.withValues(alpha: 0.5),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard_rounded, color: AppColors.textPrimary),
                selectedIcon: Icon(Icons.dashboard_rounded, color: AppColors.primaryDark),
                label: 'Ana Sayfa',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_rounded, color: AppColors.textPrimary),
                selectedIcon: Icon(Icons.bar_chart_rounded, color: AppColors.primaryDark),
                label: 'Raporlar',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_rounded, color: AppColors.textPrimary),
                selectedIcon: Icon(Icons.menu_book_rounded, color: AppColors.primaryDark),
                label: 'Derslerim',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
