import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'aktivitas_repository.dart';
import 'auth_page.dart';

class AktivitasPage extends StatefulWidget {
  const AktivitasPage({super.key});

  @override
  State<AktivitasPage> createState() => _AktivitasPageState();
}

class _AktivitasPageState extends State<AktivitasPage> {
  final _repo = AktivitasRepository();
  late Future<List<Map<String, dynamic>>> _futureData;

  @override
  void initState() {
    super.initState();
    _futureData = _repo.ambilSemua();
  }

  void _muatUlang() {
    setState(() {
      _futureData = _repo.ambilSemua();
    });
  }

  void _tampilPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  String _hariIni() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }

  Future<void> _bukaForm({Map<String, dynamic>? item}) async {
    final namaC = TextEditingController(text: item?['nama_aktivitas'] ?? '');
    final durasiC = TextEditingController(
      text: item != null ? item['durasi_menit'].toString() : '',
    );
    final catatanC = TextEditingController(text: item?['catatan'] ?? '');
    final tanggalC = TextEditingController(
      text: item?['tanggal']?.toString() ?? _hariIni(),
    );

    final simpan = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item == null ? 'Tambah Aktivitas' : 'Ubah Aktivitas'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaC,
                decoration: const InputDecoration(labelText: 'Nama Aktivitas'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: durasiC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Durasi (menit)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: catatanC,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Catatan'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: tanggalC,
                decoration: const InputDecoration(
                  labelText: 'Tanggal (YYYY-MM-DD)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx, false);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx, true);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (simpan == true) {
      final nama = namaC.text.trim();
      final durasi = int.tryParse(durasiC.text.trim()) ?? 0;
      final catatan = catatanC.text.trim();
      final tanggal = tanggalC.text.trim();

      if (nama.isEmpty || durasi <= 0 || tanggal.isEmpty) {
        _tampilPesan('Nama aktivitas, durasi (> 0), dan tanggal wajib diisi.');
      } else {
        try {
          if (item == null) {
            await _repo.tambah(
              namaAktivitas: nama,
              durasiMenit: durasi,
              catatan: catatan,
              tanggal: tanggal,
            );
          } else {
            await _repo.ubah(
              id: item['id'].toString(),
              namaAktivitas: nama,
              durasiMenit: durasi,
              catatan: catatan,
              tanggal: tanggal,
            );
          }

          if (!mounted) {
            return;
          }
          _muatUlang();
        } catch (e) {
          if (!mounted) {
            return;
          }
          _tampilPesan('Gagal menyimpan data: $e');
        }
      }
    }

    namaC.dispose();
    durasiC.dispose();
    catatanC.dispose();
    tanggalC.dispose();
  }

  Future<void> _konfirmasiHapus(String id, String nama) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Aktivitas'),
        content: Text('Yakin ingin menghapus "$nama"?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx, false);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx, true);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true) {
      return;
    }

    try {
      await _repo.hapus(id);
      if (!mounted) {
        return;
      }
      _muatUlang();
    } catch (e) {
      if (!mounted) {
        return;
      }
      _tampilPesan('Gagal menghapus data: $e');
    }
  }

  Future<void> _keluar() async {
    try {
      await Supabase.instance.client.auth.signOut();
      if (!mounted) {
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AuthPage()),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      _tampilPesan('Gagal keluar: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SehatTrack SDG3 - 143'),
        actions: [
          IconButton(
            onPressed: _muatUlang,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang',
          ),
          IconButton(
            onPressed: _keluar,
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _futureData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Gagal memuat data: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final daftar = snapshot.data ?? [];
          if (daftar.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.monitor_heart_outlined,
                    size: 48,
                    color: Colors.teal.shade200,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Belum ada catatan aktivitas sehat.',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tekan tombol + untuk menambah aktivitas.',
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
            itemCount: daftar.length,
            itemBuilder: (context, index) {
              final item = daftar[index];
              final catatan = (item['catatan'] ?? '').toString().trim();
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: Colors.teal.shade50,
                    child: const Icon(
                      Icons.directions_run,
                      color: Colors.teal,
                    ),
                  ),
                  title: Text(
                    '${item['nama_aktivitas']}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      catatan.isEmpty
                          ? '${item['durasi_menit']} menit • ${item['tanggal']}'
                          : '${item['durasi_menit']} menit • ${item['tanggal']}\n$catatan',
                    ),
                  ),
                  onTap: () {
                    _bukaForm(item: item);
                  },
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    tooltip: 'Hapus',
                    onPressed: () {
                      _konfirmasiHapus(
                        item['id'].toString(),
                        item['nama_aktivitas'].toString(),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _bukaForm();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}