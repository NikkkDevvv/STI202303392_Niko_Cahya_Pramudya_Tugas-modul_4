import 'dart:async';
import 'package:flutter/material.dart';
import 'db_helper.dart';

class TaskSqflitePage extends StatefulWidget {
  const TaskSqflitePage({super.key});

  @override
  State<TaskSqflitePage> createState() => _TaskSqflitePageState();
}

class _TaskSqflitePageState extends State<TaskSqflitePage> {
  final _searchCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  List<Map<String, dynamic>> _tasks = [];

  // Pagination State
  int _currentPage = 0;
  final int _perPage = 5;
  int _totalTasks = 0;
  bool _isLoading = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // READ: Memuat tasks dengan search & pagination
  Future<void> _loadTasks({bool resetPage = false}) async {
    if (resetPage) _currentPage = 0;

    setState(() => _isLoading = true);
    try {
      final keyword = _searchCtrl.text;
      final offset = _currentPage * _perPage;

      final data = await DbHelper.searchTasks(keyword, _perPage, offset);
      final count = await DbHelper.countTasks(keyword);

      if (!mounted) return;
      setState(() {
        _tasks = data;
        _totalTasks = count;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading tasks: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Pencarian otomatis dengan debounce 500ms
  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _loadTasks(resetPage: true);
    });
  }

  // CREATE: Menambah task baru
  Future<void> _addTask() async {
    if (_titleCtrl.text.isEmpty) return;
    await DbHelper.insert({
      'title': _titleCtrl.text,
      'description': _descCtrl.text,
      'isCompleted': 0,
    });
    _titleCtrl.clear();
    _descCtrl.clear();
    if (mounted) FocusScope.of(context).unfocus();
    _searchCtrl.clear();
    await _loadTasks(resetPage: true);
  }

  // UPDATE: Mengubah status selesai
  Future<void> _toggleComplete(Map<String, dynamic> t) async {
    await DbHelper.update(
        t['id'] as int, {'isCompleted': (t['isCompleted'] == 1 ? 0 : 1)});
    await _loadTasks();
  }

  // DELETE: Menghapus task
  Future<void> _delete(int id) async {
    await DbHelper.delete(id);
    if (_tasks.length == 1 && _currentPage > 0) {
      _currentPage--;
    }
    await _loadTasks();
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Task Baru'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Judul *'),
              autofocus: true,
            ),
            TextField(
              controller: _descCtrl,
              decoration: const InputDecoration(labelText: 'Deskripsi'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              await _addTask();
              if (mounted) Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalPages = (_totalTasks / _perPage).ceil();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task SQLite (Search & Paging)'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Cari judul task...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchCtrl.clear();
                    _loadTasks(resetPage: true);
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _tasks.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_off,
                      size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    _searchCtrl.text.isEmpty
                        ? 'Belum ada data.'
                        : 'Tidak ditemukan task dengan kata kunci "${_searchCtrl.text}"',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.only(top: 8),
              itemCount: _tasks.length,
              itemBuilder: (_, i) {
                final t = _tasks[i];
                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 4),
                  child: ListTile(
                    title: Text(
                      t['title'],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        decoration: t['isCompleted'] == 1
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Text(
                      t['description'] ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    leading: Checkbox(
                      value: t['isCompleted'] == 1,
                      onChanged: (_) => _toggleComplete(t),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.grey),
                      onPressed: () => _delete(t['id'] as int),
                    ),
                  ),
                );
              },
            ),
          ),

          // Kontrol Pagination
          if (_totalTasks > 0)
            Container(
              // Padding kanan ditambah agar tidak tertutup FAB
              padding: const EdgeInsets.fromLTRB(16, 12, 90, 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                  )
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Total: $_totalTasks item',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: _currentPage > 0
                            ? () {
                          setState(() => _currentPage--);
                          _loadTasks();
                        }
                            : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                            '${_currentPage + 1}/${totalPages == 0 ? 1 : totalPages}'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: _currentPage < totalPages - 1
                            ? () {
                          setState(() => _currentPage++);
                          _loadTasks();
                        }
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        icon: const Icon(Icons.add),
        label: const Text('Task Baru'),
      ),
    );
  }
}