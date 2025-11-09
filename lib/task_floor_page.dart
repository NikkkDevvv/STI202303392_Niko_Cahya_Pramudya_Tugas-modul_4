import 'package:flutter/material.dart';
import 'app_database.dart';
import 'task_entity.dart';

class TaskFloorPage extends StatefulWidget {
  const TaskFloorPage({super.key});

  @override
  State<TaskFloorPage> createState() => _TaskFloorPageState();
}

class _TaskFloorPageState extends State<TaskFloorPage> {
  AppDatabase? _database;
  Stream<List<Task>>? _tasksStream;

  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initDatabase();
  }

  Future<void> _initDatabase() async {
    // Inisialisasi database dan stream
    final db = await $FloorAppDatabase.databaseBuilder('app_floor.db').build();
    if (!mounted) return;
    setState(() {
      _database = db;
      _tasksStream = db.taskDao.findAllStream();
    });
  }

  // --- CRUD Operations ---
  // Catatan: Tidak perlu memanggil setState atau _load() manual
  // karena kita menggunakan Stream yang otomatis memperbarui UI.

  Future<void> _add() async {
    if (_database == null || _titleCtrl.text.isEmpty) return;
    await _database!.taskDao.insertTask(Task(
      title: _titleCtrl.text,
      description: _descCtrl.text,
    ));
    _titleCtrl.clear();
    _descCtrl.clear();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _toggle(Task t) async {
    if (_database == null) return;
    await _database!.taskDao.updateTask(Task(
      id: t.id,
      title: t.title,
      description: t.description,
      isCompleted: !t.isCompleted,
    ));
  }

  Future<void> _delete(Task t) async {
    if (_database == null) return;
    await _database!.taskDao.deleteTask(t);
  }

  // --- UI Components ---

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Task (Floor)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(hintText: 'Judul task...'),
              autofocus: true,
            ),
            TextField(
              controller: _descCtrl,
              decoration: const InputDecoration(labelText: 'Deskripsi (opsional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: _add,
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Task Floor (Stream)')),
      body: _database == null
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<List<Task>>(
        stream: _tasksStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final tasks = snapshot.data!;

          if (tasks.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada task.\nData akan muncul otomatis saat ditambah.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(8),
            itemCount: tasks.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final t = tasks[i];
              return ListTile(
                title: Text(
                  t.title,
                  style: TextStyle(
                    decoration: t.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                    color: t.isCompleted
                        ? Colors.grey
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                subtitle: t.description != null && t.description!.isNotEmpty
                    ? Text(t.description!)
                    : null,
                leading: Checkbox(
                  value: t.isCompleted,
                  onChanged: (_) => _toggle(t),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _delete(t),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}