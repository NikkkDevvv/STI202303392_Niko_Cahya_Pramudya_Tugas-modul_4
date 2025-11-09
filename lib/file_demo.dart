import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class FileDemoPage extends StatefulWidget {
  const FileDemoPage({super.key});

  @override
  State<FileDemoPage> createState() => _FileDemoPageState();
}

class _FileDemoPageState extends State<FileDemoPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _hobbyController = TextEditingController();

  Map<String, dynamic>? _profileData;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // Mendapatkan referensi ke file penyimpanan lokal
  Future<File> get _profileFile async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/profile.json');
  }

  // READ: Membaca data profil dari file JSON
  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    try {
      final file = await _profileFile;
      if (await file.exists()) {
        final content = await file.readAsString();
        final data = jsonDecode(content) as Map<String, dynamic>;
        if (mounted) {
          setState(() {
            _profileData = data;
            // Isi otomatis field input dengan data yang ada
            _nameController.text = data['name'] ?? '';
            _emailController.text = data['email'] ?? '';
            _hobbyController.text = data['hobby'] ?? '';
          });
        }
      }
    } catch (e) {
      debugPrint('Error reading profile: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat profil: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // CREATE/UPDATE: Menyimpan data profil ke file JSON
  Future<void> _saveProfile() async {
    if (_nameController.text.isEmpty || _emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama dan Email wajib diisi!')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final file = await _profileFile;
      final data = {
        'name': _nameController.text,
        'email': _emailController.text,
        'hobby': _hobbyController.text,
        'last_updated': DateTime.now().toIso8601String(),
      };
      // Simpan dengan format JSON yang rapi (indented)
      await file.writeAsString(const JsonEncoder.withIndent('  ').convert(data));
      await _loadProfile(); // Refresh tampilan
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil berhasil disimpan!')),
        );
        FocusScope.of(context).unfocus();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan profil: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // DELETE: Menghapus file profil
  Future<void> _deleteProfile() async {
    // Konfirmasi sebelum menghapus
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Profil?'),
        content: const Text('Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        final file = await _profileFile;
        if (await file.exists()) {
          await file.delete();
          if (mounted) {
            setState(() {
              _profileData = null;
              _nameController.clear();
              _emailController.clear();
              _hobbyController.clear();
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profil berhasil dihapus.')),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menghapus profil: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('File Storage (Profil JSON)'),
        actions: [
          // Tombol hapus hanya muncul jika ada data profil
          if (_profileData != null)
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: 'Hapus Profil',
              onPressed: _isLoading ? null : _deleteProfile,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tampilkan Kartu Profil jika data ada
            if (_profileData != null) ...[
              Card(
                color: Theme.of(context).colorScheme.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _profileData!['name'],
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(
                        _profileData!['email'],
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (_profileData!['hobby'] != null &&
                          _profileData!['hobby'].isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text('Hobi: ${_profileData!['hobby']}'),
                        ),
                      const Divider(),
                      Text(
                        'Terakhir diupdate:\n${_profileData!['last_updated']}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Edit Profil',
                style:
                TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
            ],

            // Form Input
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _hobbyController,
              decoration: const InputDecoration(
                labelText: 'Hobi (Opsional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.star),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saveProfile,
              icon: const Icon(Icons.save),
              label: const Text('Simpan Profil ke JSON'),
            ),
          ],
        ),
      ),
    );
  }
}