import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'task_api_model.dart';
import 'task_api_service.dart';

class ApiDemoPage extends StatefulWidget {
  const ApiDemoPage({super.key});

  @override
  State<ApiDemoPage> createState() => _ApiDemoPageState();
}

class _ApiDemoPageState extends State<ApiDemoPage> {
  late final TaskApiService _apiService;
  List<TaskDto> _tasks = [];
  bool _isLoading = false;

  final _titleCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Konfigurasi timeout untuk Dio agar tidak menunggu terlalu lama jika jaringan bermasalah
    final dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ));
    _apiService = TaskApiService(dio);
    _loadTasks();
  }

  // Helper untuk menampilkan pesan feedback ke pengguna
  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // --- CRUD OPERATIONS ---

  // READ: Mengambil data dari API
  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    try {
      final tasks = await _apiService.getTasks();
      if (mounted) {
        setState(() {
          // Membatasi hanya 15 data untuk demo agar ringan
          _tasks = tasks.take(15).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showSnackBar('Gagal memuat data: $e', isError: true);
      }
    }
  }

  // CREATE: Menambah task baru
  Future<void> _addTask(String title) async {
    try {
      // ID 201 adalah standar sukses dari JSONPlaceholder untuk data baru
      final newTask = TaskDto(id: 201, title: title, isCompleted: false);
      await _apiService.createTask(newTask);

      // Update UI secara manual karena ini mock API
      setState(() => _tasks.insert(0, newTask));
      _showSnackBar('Task berhasil dibuat (Simulasi)');
    } catch (e) {
      _showSnackBar('Gagal membuat task: $e', isError: true);
    }
  }

  // UPDATE: Mengubah status task
  Future<void> _toggleTask(TaskDto task) async {
    final newStatus = !task.isCompleted;
    final oldStatus = task.isCompleted;

    // Optimistic Update: Ubah UI duluan agar terasa cepat
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _tasks[index] =
            TaskDto(id: task.id, title: task.title, isCompleted: newStatus);
      }
    });

    try {
      await _apiService.updateTask(task.id!,
          TaskDto(id: task.id, title: task.title, isCompleted: newStatus));
    } catch (e) {
      // Jika gagal, kembalikan ke status semula (Rollback)
      if (mounted) {
        setState(() {
          final index = _tasks.indexWhere((t) => t.id == task.id);
          if (index != -1) {
            _tasks[index] = TaskDto(
                id: task.id, title: task.title, isCompleted: oldStatus);
          }
        });
        _showSnackBar('Gagal update status: $e', isError: true);
      }
    }
  }

  // DELETE: Menghapus task
  Future<void> _deleteTask(int id) async {
    final indexBackup = _tasks.indexWhere((t) => t.id == id);
    final taskBackup = _tasks[indexBackup];

    // Optimistic Delete: Hapus dari UI duluan
    setState(() => _tasks.removeAt(indexBackup));

    try {
      await _apiService.deleteTask(id);
      _showSnackBar('Task dihapus (Simulasi)');
    } catch (e) {
      // Rollback jika gagal
      if (mounted) {
        setState(() => _tasks.insert(indexBackup, taskBackup));
        _showSnackBar('Gagal menghapus: $e', isError: true);
      }
    }
  }

  // --- UI COMPONENTS ---

  void _showAddDialog() {
    _titleCtrl.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Task Baru'),
        content: TextField(
          controller: _titleCtrl,
          decoration: const InputDecoration(hintText: 'Judul task...'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (_titleCtrl.text.isNotEmpty) {
                Navigator.pop(ctx);
                _addTask(_titleCtrl.text);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Warna teks default mengikuti tema (terang/gelap)
    final defaultTextColor = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      appBar: AppBar(
        title: const Text('API CRUD (JSONPlaceholder)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadTasks,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
        padding: const EdgeInsets.all(8),
        itemCount: _tasks.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final task = _tasks[index];
          return ListTile(
            leading: Checkbox(
              value: task.isCompleted,
              onChanged: (_) => _toggleTask(task),
            ),
            title: Text(
              task.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                decoration:
                task.isCompleted ? TextDecoration.lineThrough : null,
                // Warna teks abu-abu jika selesai, jika belum ikuti tema
                color: task.isCompleted ? Colors.grey : defaultTextColor,
              ),
            ),
            subtitle: Text('ID: ${task.id}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _deleteTask(task.id!),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        icon: const Icon(Icons.add),
        label: const Text('POST Task'),
      ),
    );
  }
}