import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/colors.dart';
import '../bloc/record_bloc.dart';
import '../bloc/record_event.dart';
import '../bloc/record_state.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  int _weekOffset = 0;

  @override
  void initState() {
    super.initState();
    _loadWeeklyData();
  }

  void _loadWeeklyData() {
    final now = DateTime.now();
    // Find Monday of this week, offset by selected weeks
    final monday = now.subtract(Duration(days: now.weekday - 1)).add(Duration(days: _weekOffset * 7));
    final sunday = monday.add(const Duration(days: 6));
    
    final startOfWeek = monday.toIso8601String().substring(0, 10);
    final endOfWeek = sunday.toIso8601String().substring(0, 10);

    context.read<RecordBloc>().add(LoadWeeklyRecordsEvent(
          startDate: startOfWeek,
          endDate: endOfWeek,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1)).add(Duration(days: _weekOffset * 7));
    final sunday = monday.add(const Duration(days: 6));

    final df = DateFormat('d MMMM', 'tr_TR');
    final weekText = '${df.format(monday)} - ${df.format(sunday)}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Raporlarım'),
        actions: [
          if (_weekOffset != 0)
            TextButton(
              onPressed: () {
                setState(() {
                  _weekOffset = 0;
                });
                _loadWeeklyData();
              },
              child: const Text(
                'Bu Hafta',
                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark),
              ),
            ),
        ],
      ),
      body: BlocBuilder<RecordBloc, RecordState>(
        builder: (context, state) {
          // Calculate weekly statistics
          int totalQuestions = 0;
          int totalCorrect = 0;
          int totalIncorrect = 0;

          // Map to keep track of daily totals
          final Map<String, int> dailyTotals = {};
          final List<String> daysOfWeek = [];

          for (int i = 0; i < 7; i++) {
            final dayDate = monday.add(Duration(days: i));
            final dayStr = dayDate.toIso8601String().substring(0, 10);
            daysOfWeek.add(dayStr);
            dailyTotals[dayStr] = 0;
          }

          for (final record in state.weeklyRecords) {
            totalQuestions += record.totalQuestions;
            totalCorrect += record.correctCount;
            totalIncorrect += record.incorrectCount;

            if (dailyTotals.containsKey(record.date)) {
              dailyTotals[record.date] = (dailyTotals[record.date] ?? 0) + record.totalQuestions;
            }
          }

          final double accuracy = totalQuestions == 0 ? 0.0 : totalCorrect / totalQuestions;
          final double dailyAverage = totalQuestions / 7.0;

          // Find max value for scaling chart
          double maxQuestions = 0;
          for (final total in dailyTotals.values) {
            if (total > maxQuestions) {
              maxQuestions = total.toDouble();
            }
          }
          final double maxYValue = maxQuestions == 0 ? 20.0 : (maxQuestions * 1.2).ceilToDouble();

          // Prepare bar groups for fl_chart
          final List<BarChartGroupData> barGroups = List.generate(7, (index) {
            final dayStr = daysOfWeek[index];
            final double value = (dailyTotals[dayStr] ?? 0).toDouble();

            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: value,
                  color: AppColors.primary,
                  width: 20,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: maxYValue,
                    color: AppColors.border.withValues(alpha: 0.3),
                  ),
                ),
              ],
            );
          });

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              _loadWeeklyData();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Week selector navigation
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border, width: 0.8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left_rounded, size: 28, color: AppColors.textPrimary),
                          onPressed: () {
                            setState(() {
                              _weekOffset--;
                            });
                            _loadWeeklyData();
                          },
                        ),
                        Text(
                          weekText,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_right_rounded, size: 28, color: AppColors.textPrimary),
                          onPressed: () {
                            setState(() {
                              _weekOffset++;
                            });
                            _loadWeeklyData();
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  if (state.isWeeklyLoading)
                    const SizedBox(
                      height: 300,
                      child: Center(
                        child: CircularProgressIndicator(color: AppColors.primary),
                      ),
                    )
                  else ...[
                    // Chart Card
                    Container(
                      height: 300,
                      width: double.infinity,
                      padding: const EdgeInsets.only(top: 24, bottom: 12, left: 8, right: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: AppColors.border, width: 1),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.shadow,
                            blurRadius: 15,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: totalQuestions == 0
                          ? const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.bar_chart_outlined, size: 60, color: AppColors.textLight),
                                  SizedBox(height: 12),
                                  Text(
                                    'Bu hafta henüz çözülmüş soru yok.',
                                    style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            )
                          : BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                maxY: maxYValue,
                                barTouchData: BarTouchData(
                                  enabled: true,
                                  touchTooltipData: BarTouchTooltipData(
                                    getTooltipColor: (group) => AppColors.primaryDark,
                                    tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                      return BarTooltipItem(
                                        '${rod.toY.round()} Soru',
                                        const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                      );
                                    },
                                  ),
                                ),
                                titlesData: FlTitlesData(
                                  show: true,
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        const days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
                                        if (value >= 0 && value < 7) {
                                          return Padding(
                                            padding: const EdgeInsets.only(top: 8.0),
                                            child: Text(
                                              days[value.toInt()],
                                              style: const TextStyle(
                                                color: AppColors.textPrimary,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                          );
                                        }
                                        return const SizedBox();
                                      },
                                      reservedSize: 32,
                                    ),
                                  ),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 36,
                                      getTitlesWidget: (value, meta) {
                                        if (value % 20 == 0 || value == maxYValue || value == 0) {
                                          return Text(
                                            value.toInt().toString(),
                                            style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          );
                                        }
                                        return const SizedBox();
                                      },
                                    ),
                                  ),
                                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                ),
                                gridData: const FlGridData(show: false),
                                borderData: FlBorderData(show: false),
                                barGroups: barGroups,
                              ),
                            ),
                    ),
                    const SizedBox(height: 32),

                    // Statistics Cards
                    Text(
                      'Haftalık İstatistikler',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            context,
                            title: 'Toplam Çözülen',
                            value: '$totalQuestions',
                            subtitle: 'Soru',
                            color: AppColors.primaryLight,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildStatCard(
                            context,
                            title: 'Doğru Oranı',
                            value: '${(accuracy * 100).round()}%',
                            subtitle: '$totalCorrect Doğru / $totalIncorrect Yanlış',
                            color: AppColors.secondary.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildLongStatCard(
                      context,
                      title: 'Günlük Soru Ortalaman',
                      value: dailyAverage.toStringAsFixed(1),
                      subtitle: 'Her gün çözdüğün ortalama soru sayısı',
                      icon: Icons.insights_rounded,
                      color: AppColors.pastelRainbow[5],
                    ),
                    const SizedBox(height: 32),

                    // Daily Detail Section
                    Text(
                      'Günlük Detaylar',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 12),

                    Column(
                      children: List.generate(7, (index) {
                        final dayDate = monday.add(Duration(days: index));
                        final dayStr = dayDate.toIso8601String().substring(0, 10);
                        final dayRecords = state.weeklyRecords.where((r) => r.date == dayStr).toList();
                        
                        final dayName = DateFormat('EEEE', 'tr_TR').format(dayDate);
                        final dayDateFormatted = DateFormat('d MMMM', 'tr_TR').format(dayDate);
                        
                        final dayCorrect = dayRecords.fold(0, (sum, r) => sum + r.correctCount);
                        final dayIncorrect = dayRecords.fold(0, (sum, r) => sum + r.incorrectCount);
                        final dayTotal = dayCorrect + dayIncorrect;

                        if (dayTotal == 0) {
                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.border, width: 0.8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '$dayName ($dayDateFormatted)',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                const Text(
                                  'Soru çözülmedi',
                                  style: TextStyle(
                                    color: AppColors.textLight,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.border, width: 0.8),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.shadow,
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ExpansionTile(
                            shape: const Border(),
                            title: Text(
                              '$dayName ($dayDateFormatted)',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.correct.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '$dayCorrect Doğru',
                                      style: const TextStyle(
                                        color: AppColors.correct,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.incorrect.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '$dayIncorrect Yanlış',
                                      style: const TextStyle(
                                        color: AppColors.incorrect,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Toplam: $dayTotal',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 20, right: 20, bottom: 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Divider(color: AppColors.border),
                                    const SizedBox(height: 8),
                                    ...dayRecords.map((record) {
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 6),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              record.lessonName ?? 'Bilinmeyen Ders',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.correct.withValues(alpha: 0.1),
                                                    borderRadius: BorderRadius.circular(6),
                                                  ),
                                                  child: Text(
                                                    '${record.correctCount} Doğru',
                                                    style: const TextStyle(
                                                      color: AppColors.correct,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.incorrect.withValues(alpha: 0.1),
                                                    borderRadius: BorderRadius.circular(6),
                                                  ),
                                                  child: Text(
                                                    '${record.incorrectCount} Yanlış',
                                                    style: const TextStyle(
                                                      color: AppColors.incorrect,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              )
                            ],
                          ),
                        );
                      }),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 28,
                  color: AppColors.textPrimary,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLongStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border, width: 0.8),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.white,
            radius: 26,
            child: Icon(icon, color: AppColors.primaryDark, size: 28),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
