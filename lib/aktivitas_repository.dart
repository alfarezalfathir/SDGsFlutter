import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';

class AktivitasRepository {
  final SupabaseClient _client = Supabase.instance.client;
  static const String _table = 'aktivitas_sehat';

  Future<List<Map<String, dynamic>>> ambilSemua() async {
    final res = await _client
        .from(_table)
        .select('id, user_id, nama_aktivitas, durasi_menit, catatan, tanggal, created_at')
        .order('tanggal', ascending: false)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(res);
  }

  Future<void> tambah({
    required String namaAktivitas,
    required int durasiMenit,
    required String catatan,
    required String tanggal,
  }) async {
    await _client.from(_table).insert({
      'nama_aktivitas': namaAktivitas,
      'durasi_menit': durasiMenit,
      'catatan': catatan,
      'tanggal': tanggal,
    });
  }

  Future<void> ubah({
    required String id,
    required String namaAktivitas,
    required int durasiMenit,
    required String catatan,
    required String tanggal,
  }) async {
    await _client.from(_table).update({
      'nama_aktivitas': namaAktivitas,
      'durasi_menit': durasiMenit,
      'catatan': catatan,
      'tanggal': tanggal,
    }).eq('id', id);
  }

  Future<void> hapus(String id) async {
    await _client.from(_table).delete().eq('id', id);
  }
}