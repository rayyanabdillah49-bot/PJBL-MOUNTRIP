import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class SupabaseService {
  // =====================
  // AUTH
  // =====================

  static Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
    String role = 'ketua',
  }) async {
    return await supabase.auth.signUp(
      email: email,
      password: password,
      data: {'name': name, 'role': role},
    );
  }

  static Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    return await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> logout() async {
    await supabase.auth.signOut();
  }

  static User? get currentUser => supabase.auth.currentUser;

  // =====================
  // PROFILE
  // =====================

  static Future<Map<String, dynamic>?> getProfile() async {
    final uid = currentUser?.id;
    if (uid == null) return null;
    final res = await supabase.from('profiles').select().eq('id', uid).single();
    return res;
  }

  static Future<void> updateProfile({String? name, String? avatarUrl}) async {
    final uid = currentUser?.id;
    if (uid == null) return;
    await supabase.from('profiles').update({
      if (name != null) 'full_name': name,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
    }).eq('id', uid);
  }

  static Future<String?> uploadAvatar(File file) async {
    final uid = currentUser?.id;
    if (uid == null) return null;
    final ext = file.path.split('.').last;
    final path = '$uid/avatar.$ext';
    await supabase.storage.from('profile').upload(
      path, file,
      fileOptions: const FileOptions(upsert: true),
    );
    return supabase.storage.from('profile').getPublicUrl(path);
  }

  // =====================
  // MOUNTAINS
  // =====================

  static Future<List<Map<String, dynamic>>> getMountains({
    String? search,
    String? provinsi,
  }) async {
    var query = supabase.from('mountains').select();
    if (search != null && search.isNotEmpty) {
      query = query.ilike('nama', '%$search%');
    }
    if (provinsi != null && provinsi.isNotEmpty) {
      query = query.eq('provinsi', provinsi);
    }
    final res = await query.order('nama');
    return List<Map<String, dynamic>>.from(res);
  }

  static Future<Map<String, dynamic>?> getMountainById(String id) async {
    final res = await supabase.from('mountains').select().eq('id', id).single();
    return res;
  }

  // =====================
  // BOOKINGS
  // =====================

  static Future<int> getAvailableQuota({
    required String mountainId,
    required DateTime tanggal,
  }) async {
    final tanggalStr = '${tanggal.year}-${tanggal.month.toString().padLeft(2,'0')}-${tanggal.day.toString().padLeft(2,'0')}';
    final result = await supabase.rpc('get_available_quota', params: {
      'p_mountain_id': mountainId,
      'p_tanggal': tanggalStr,
    });
    return result as int;
  }

  static Future<String> createBooking({
    required String mountainId,
    required DateTime tanggal,
    required int jumlahTiket,
    required int totalHarga,
  }) async {
    final uid = currentUser?.id;
    if (uid == null) throw Exception('Belum login');
    final res = await supabase.from('bookings').insert({
      'user_id': uid,
      'mountain_id': mountainId,
      'tanggal': tanggal.toIso8601String().split('T').first,
      'jumlah_tiket': jumlahTiket,
      'total_harga': totalHarga,
      'status': 'draft',
    }).select('id').single();
    return res['id'].toString();
  }

  static Future<List<Map<String, dynamic>>> getBookings() async {
    final uid = currentUser?.id;
    if (uid == null) return [];
    final res = await supabase
        .from('bookings')
        .select('*, mountains(nama, lokasi, image_url)')
        .eq('user_id', uid)
        .neq('status', 'draft')
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  static Future<void> updateBookingStatus(String bookingId, String status) async {
    await supabase.from('bookings').update({'status': status}).eq('id', bookingId);
  }

  static Future<void> savePayment({
    required int amount,
    required String paymentMethod,
    required String bookingId,
  }) async {
    await supabase.from('payments').insert({
      'booking_id': bookingId,
      'amount': amount,
      'status': 'pending',
      'payment_method': paymentMethod,
    });
  }

  static Future<void> cancelBooking(String bookingId) async {
    await supabase.from('bookings').update({'status': 'cancelled'}).eq('id', bookingId);
  }

  static Future<void> deleteBooking(String bookingId) async {
    await supabase.from('bookings').delete().eq('id', bookingId);
  }

  // =====================
  // NOTES / CATATAN
  // =====================

  static Future<List<Map<String, dynamic>>> getNotes() async {
    final uid = currentUser?.id;
    if (uid == null) return [];
    final res = await supabase.from('notes').select().eq('user_id', uid).order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  static Future<void> createNote({required String judul, required String isi}) async {
    final uid = currentUser?.id;
    if (uid == null) return;
    await supabase.from('notes').insert({'user_id': uid, 'judul': judul, 'isi': isi});
  }

  static Future<void> updateNote({required String id, required String judul, required String isi}) async {
    await supabase.from('notes').update({
      'judul': judul,
      'isi': isi,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  static Future<void> deleteNote(String id) async {
    await supabase.from('notes').delete().eq('id', id);
  }

  // =====================
  // NOTIFICATIONS
  // =====================

  static Future<List<Map<String, dynamic>>> getNotifications() async {
    final uid = currentUser?.id;
    if (uid == null) return [];
    final res = await supabase.from('notifications').select().eq('user_id', uid).order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  // =====================
  // ULASAN / REVIEW
  // =====================

  static Future<void> saveReview({
    required String bookingId,
    required String mountainId,
    required int rating,
    required String komentar,
  }) async {
    final uid = currentUser?.id;
    if (uid == null) return;
    await supabase.from('ulasan').upsert({
      'user_id': uid,
      'booking_id': bookingId,
      'mountain_id': mountainId,
      'rating': rating,
      'komentar': komentar,
    }, onConflict: 'booking_id');
  }

  static Future<Map<String, dynamic>?> getReview(String bookingId) async {
    return await supabase.from('ulasan').select().eq('booking_id', bookingId).maybeSingle();
  }

  static Future<void> markNotificationRead(String id) async {
    await supabase.from('notifications').update({'is_read': true}).eq('id', id);
  }

  static Future<void> addNotification({required String judul, required String pesan}) async {
    final uid = currentUser?.id;
    if (uid == null) return;
    await supabase.from('notifications').insert({'user_id': uid, 'judul': judul, 'pesan': pesan});
  }

  // =====================
  // POS PERIZINAN
  // =====================

  static Future<String?> savePosIzin({
    required String bookingId,
    required String mountainName,
    required String tanggal,
    required int jumlahTiket,
    required String jalurMasuk,
    required String jalurKeluar,
    String? catatanMasuk,
    String? catatanKeluar,
  }) async {
    try {
      final res = await supabase.from('pos_perizinan').insert({
        'booking_id'    : bookingId,
        'mountain_name' : mountainName,
        'tanggal'       : tanggal,
        'jumlah_tiket'  : jumlahTiket,
        'jalur_masuk'   : jalurMasuk,
        'jalur_keluar'  : jalurKeluar,
        'catatan_masuk' : catatanMasuk,
        'catatan_keluar': catatanKeluar,
      }).select('id').single();
      return res['id'] as String?;
    } catch (e) {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getPosIzin(String bookingId) async {
    try {
      return await supabase.from('pos_perizinan').select().eq('booking_id', bookingId).maybeSingle();
    } catch (e) {
      return null;
    }
  }

  // =====================
  // DATA DIRI
  // =====================

  static Future<bool> saveDataDiri({
    required String bookingId,
    String? posIzinId,
    required String nama,
    required String nik,
    required String noHp,
    String? kotaAsal,
    String? kontakDarurat,
    List<Map<String, String?>> anggota = const [], // String? untuk support null profile_id & hp
  }) async {
    try {
      final ketua = await supabase.from('data_diri_ketua').insert({
        'booking_id'      : bookingId,
        'pos_perizinan_id': posIzinId,
        'nama'            : nama,
        'nik'             : nik,
        'no_hp'           : noHp,
        'kota_asal'       : kotaAsal,
        'kontak_darurat'  : kontakDarurat,
      }).select('id').single();

      if (anggota.isNotEmpty) {
        await supabase.from('data_diri_anggota').insert(
          anggota.asMap().entries.map((e) => {
            'booking_id': bookingId,
            'ketua_id'  : ketua['id'],
            'urutan'    : e.key + 1,
            'nama'      : e.value['nama']       ?? '',
            'nik'       : e.value['nik']        ?? '',
            'no_hp'     : e.value['hp'],
            'profile_id': e.value['profile_id'],
          }).toList(),
        );
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getDataDiri(String bookingId) async {
    try {
      final ketua = await supabase.from('data_diri_ketua').select().eq('booking_id', bookingId).maybeSingle();
      if (ketua == null) return null;
      final anggota = await supabase.from('data_diri_anggota').select().eq('booking_id', bookingId).order('urutan');
      return {...ketua, 'anggota': anggota};
    } catch (e) {
      return null;
    }
  }
}