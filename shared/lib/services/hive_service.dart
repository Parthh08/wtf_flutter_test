import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

final hiveServiceProvider = Provider((ref) => HiveService());

class HiveService {
  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox('cache');
  }

  Future<void> save(String key, dynamic value) async {
    final box = Hive.box('cache');
    await box.put(key, jsonEncode(value));
  }

  dynamic read(String key) {
    final box = Hive.box('cache');
    final data = box.get(key);
    if (data != null) {
      return jsonDecode(data);
    }
    return null;
  }
}
