import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme_manager.dart';

class PrefsDemoPage extends StatefulWidget {
  const PrefsDemoPage({super.key});

  @override
  State<PrefsDemoPage> createState() => PrefsDemoPageState();
}

class PrefsDemoPageState extends State<PrefsDemoPage> {
  final _controller = TextEditingController();
  String _storedText = '';
  bool _darkMode = false;
  String _language = 'Indonesia';
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  // READ: Memuat semua preferensi yang tersimpan
  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _storedText = prefs.getString('greeting') ?? '';
      _darkMode = prefs.getBool('darkMode') ?? false;
      _language = prefs.getString('language') ?? 'Indonesia';
      _notificationsEnabled = prefs.getBool('notifications') ?? true;
    });
  }

  // SAVE: Menyimpan teks salam
  Future<void> _saveText() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('greeting', _controller.text);
    _controller.clear();
    if (mounted) FocusScope.of(context).unfocus();
    await _loadPrefs();
  }

  // SAVE: Mengubah mode gelap (lokal & global)
  Future<void> _toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
    if (mounted) setState(() => _darkMode = value);
    themeModeNotifier.value = value ? ThemeMode.dark : ThemeMode.light;
  }

  // SAVE: Mengubah bahasa
  Future<void> _setLanguage(String? value) async {
    if (value != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language', value);
      if (mounted) setState(() => _language = value);
    }
  }

  // SAVE: Mengubah status notifikasi
  Future<void> _toggleNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', value);
    if (mounted) setState(() => _notificationsEnabled = value);
  }

  // EXPORT: Mengekspor semua preferensi ke JSON
  Future<void> _exportJson() async {
    final Map<String, dynamic> data = {
      'greeting': _storedText,
      'darkMode': _darkMode,
      'language': _language,
      'notifications': _notificationsEnabled,
    };
    final jsonString = const JsonEncoder.withIndent('  ').convert(data);

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export JSON Preferensi'),
        content: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              jsonString,
              style: const TextStyle(fontFamily: 'monospace'),
            ),
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('JSON berhasil disalin (Simulasi)')),
              );
            },
            icon: const Icon(Icons.copy),
            label: const Text('Salin & Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prefs Demo (Bab 1)'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Kartu Pengaturan Umum
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Mode Gelap'),
                  secondary:
                  Icon(_darkMode ? Icons.dark_mode : Icons.light_mode),
                  value: _darkMode,
                  onChanged: _toggleDarkMode,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Aktifkan Notifikasi'),
                  subtitle: const Text('Terima pemberitahuan aplikasi'),
                  secondary: const Icon(Icons.notifications),
                  value: _notificationsEnabled,
                  onChanged: _toggleNotifications,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: const Text('Bahasa Aplikasi'),
                  trailing: DropdownButton<String>(
                    value: _language,
                    underline: Container(),
                    items: ['Indonesia', 'English', 'Jawa', 'Sunda']
                        .map((lang) => DropdownMenuItem(
                      value: lang,
                      child: Text(lang),
                    ))
                        .toList(),
                    onChanged: _setLanguage,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Input Salam
          const Text(
            'Simpan Data Sederhana',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              labelText: 'Tulis salam pembuka',
              hintText: 'Misal: Hai Niko!',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.edit),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _saveText,
            icon: const Icon(Icons.save),
            label: const Text('Simpan Salam'),
          ),
          const SizedBox(height: 12),

          // Tampilan Data Tersimpan
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline,
                    color: Theme.of(context).colorScheme.onSecondaryContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Tersimpan: ${_storedText.isEmpty ? "(belum ada data)" : _storedText}',
                    style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),
          const Divider(),

          // Tombol Ekspor JSON
          OutlinedButton.icon(
            onPressed: _exportJson,
            icon: const Icon(Icons.file_download),
            label: const Text('Ekspor Semua Preferensi ke JSON'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),
        ],
      ),
    );
  }
}