import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/colors.dart';
import '../../../lessons/domain/entities/lesson.dart';
import '../../../lessons/presentation/bloc/lesson_bloc.dart';
import '../../../lessons/presentation/bloc/lesson_state.dart';
import '../../domain/entities/study_record.dart';
import '../bloc/record_bloc.dart';
import '../bloc/record_event.dart';
import '../bloc/record_state.dart';

class AddRecordPage extends StatefulWidget {
  const AddRecordPage({super.key});

  @override
  State<AddRecordPage> createState() => _AddRecordPageState();
}

class _AddRecordPageState extends State<AddRecordPage> {
  final _formKey = GlobalKey<FormState>();
  Lesson? _selectedLesson;
  final TextEditingController _correctController = TextEditingController(text: '');
  final TextEditingController _incorrectController = TextEditingController(text: '');

  @override
  void dispose() {
    _correctController.dispose();
    _incorrectController.dispose();
    super.dispose();
  }

  void _saveRecord() {
    if (_formKey.currentState!.validate()) {
      if (_selectedLesson == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lütfen bir ders seçin.'),
            backgroundColor: AppColors.incorrect,
          ),
        );
        return;
      }

      final correct = int.tryParse(_correctController.text) ?? 0;
      final incorrect = int.tryParse(_incorrectController.text) ?? 0;
      final todayStr = DateTime.now().toIso8601String().substring(0, 10);

      final record = StudyRecord(
        lessonId: _selectedLesson!.id!,
        correctCount: correct,
        incorrectCount: incorrect,
        date: todayStr,
      );

      context.read<RecordBloc>().add(
            AddRecordEvent(record: record, todayDate: todayStr),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yeni Soru Girişi'),
      ),
      body: BlocListener<RecordBloc, RecordState>(
        listener: (context, state) {
          if (state.actionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Başarıyla kaydedildi! 🎉'),
                backgroundColor: AppColors.correct,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
            Navigator.pop(context);
          }
          if (state.error != null && state.error!.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.error!),
                backgroundColor: AppColors.incorrect,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: BlocBuilder<LessonBloc, LessonState>(
            builder: (context, lessonState) {
              if (lessonState is LessonLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }

              if (lessonState is LessonsLoaded) {
                final lessons = lessonState.lessons;

                if (lessons.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          size: 72,
                          color: AppColors.incorrect,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Kayıt Giremezsin!',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 12),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24),
                          child: Text(
                            'Soru çözümü girmek için önce en az 1 ders eklemiş olman gerekiyor. Lütfen "Derslerim" sekmesine giderek ders ekle.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                        const SizedBox(height: 24),
                        OutlinedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Text('Geri Dön'),
                        ),
                      ],
                    ),
                  );
                }

                return Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Hangi dersin sorularını çözdün?',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        
                        // Lesson Selection Dropdown
                        DropdownButtonFormField<Lesson>(
                          decoration: const InputDecoration(
                            hintText: 'Ders Seçin',
                          ),
                          initialValue: _selectedLesson,
                          items: lessons.map((lesson) {
                            return DropdownMenuItem<Lesson>(
                              value: lesson,
                              child: Text(
                                lesson.name,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedLesson = val;
                            });
                          },
                          validator: (value) => value == null ? 'Lütfen bir ders seçin' : null,
                        ),
                        const SizedBox(height: 24),

                        // Correct Count Field
                        const Text(
                          'Doğru Soru Sayısı',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _correctController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: const InputDecoration(
                            hintText: 'Örn: 25',
                            prefixIcon: Icon(Icons.check_circle_outline_rounded, color: AppColors.correct),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Lütfen doğru sayısını girin';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),

                        // Incorrect Count Field
                        const Text(
                          'Yanlış Soru Sayısı',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _incorrectController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: const InputDecoration(
                            hintText: 'Örn: 3',
                            prefixIcon: Icon(Icons.cancel_outlined, color: AppColors.incorrect),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Lütfen yanlış sayısını girin (yoksa 0 yazabilirsiniz)';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 48),

                        // Save Button
                        ElevatedButton(
                          onPressed: _saveRecord,
                          child: const Text('Kaydet ve Tamamla 🚀'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return const Center(child: Text('Yükleniyor...'));
            },
          ),
        ),
      ),
    );
  }
}
