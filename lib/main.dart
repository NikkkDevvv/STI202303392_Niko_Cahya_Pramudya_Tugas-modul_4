import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme_manager.dart';
import 'prefs_demo.dart';
import 'file_demo.dart';
import 'task_sqflite_page.dart';
import 'task_floor_page.dart';
import 'api_demo_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Muat preferensi tema terakhir yang tersimpan
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('darkMode') ?? false;
  themeModeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;

  runApp(const DataPlaygroundApp());
}

class DataPlaygroundApp extends StatelessWidget {
  const DataPlaygroundApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Menggunakan ValueListenableBuilder agar seluruh aplikasi merespons perubahan tema
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, currentMode, child) {
        return MaterialApp(
          title: 'Flutter Data Playground',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Colors.blue,
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Colors.blue,
            brightness: Brightness.dark,
          ),
          themeMode: currentMode,
          home: const HomeTabs(),
        );
      },
    );
  }
}

class HomeTabs extends StatefulWidget {
  const HomeTabs({super.key});

  @override
  State<HomeTabs> createState() => _HomeTabsState();
}

class _HomeTabsState extends State<HomeTabs> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Menggunakan TabBarView untuk navigasi antar halaman tugas
      body: TabBarView(
        controller: _tabController,
        children: const [
          PrefsDemoPage(), // Bab 1
          FileDemoPage(), // Bab 2
          TaskSqflitePage(), // Bab 3
          TaskFloorPage(), // Bab 4
          ApiDemoPage(), // Bab 5-6
        ],
      ),
      // TabBar diletakkan di bawah agar lebih mudah dijangkau
      bottomNavigationBar: Material(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).colorScheme.primary,
          unselectedLabelColor: Colors.grey,
          indicatorSize: TabBarIndicatorSize.label,
          // Ikon disesuaikan dengan topik masing-masing bab
          tabs: const [
            Tab(icon: Icon(Icons.settings), text: 'Prefs'),
            Tab(icon: Icon(Icons.file_present), text: 'File'),
            Tab(icon: Icon(Icons.storage), text: 'SQLite'),
            Tab(icon: Icon(Icons.table_chart), text: 'Floor'),
            Tab(icon: Icon(Icons.cloud), text: 'API'),
          ],
        ),
      ),
    );
  }
}