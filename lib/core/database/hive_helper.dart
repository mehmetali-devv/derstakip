import 'package:hive_flutter/hive_flutter.dart';

class HiveHelper {
  static const String lessonsBoxName = 'lessons';
  static const String recordsBoxName = 'records';

  static final HiveHelper instance = HiveHelper._init();
  HiveHelper._init();

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(lessonsBoxName);
    await Hive.openBox(recordsBoxName);
  }

  Box get lessonsBox => Hive.box(lessonsBoxName);
  Box get recordsBox => Hive.box(recordsBoxName);

  // Auto-increment helper for unique integer keys
  int getNextId(Box box) {
    if (box.isEmpty) return 1;
    final keys = box.keys.cast<int>();
    return keys.reduce((value, element) => value > element ? value : element) + 1;
  }
}
