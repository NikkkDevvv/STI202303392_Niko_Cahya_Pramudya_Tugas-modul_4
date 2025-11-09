import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

Future<void> ensurePreloadedDb() async {
  // 1. Dapatkan path lokasi database di perangkat Android/iOS
  final dbDir = await getDatabasesPath();
  final dbPath = p.join(dbDir, 'tasks.db');

  // 2. Cek apakah file sudah ada
  final exists = await File(dbPath).exists();

  if (!exists) {
    // 3. Jika belum ada, baca dari assets
    print('Preloading database from assets...');
    try {
      // Pastikan direktori tujuan ada
      await Directory(p.dirname(dbPath)).create(recursive: true);

      // Salin data byte per byte
      final data = await rootBundle.load('assets/db/tasks.db');
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );

      // Tulis ke file tujuan
      await File(dbPath).writeAsBytes(bytes, flush: true);
      print('Database preloaded successfully.');
    } catch (e) {
      print('Error preloading database: $e');
    }
  }
}