import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../service/supabase_service.dart';
import 'notifikasi_page.dart';
import 'riwayat_page.dart';
import 'login_page.dart';
import 'register_page.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  bool _isLoggedIn = false;
  String _userName = '';
  String _userEmail = '';
  String? _avatarUrl;
  bool _uploadingAvatar = false;
  bool _isProcessing = false; // Tambahan loading state untuk logout & delete

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = SupabaseService.currentUser;
    if (user == null) {
      if (mounted) setState(() => _isLoggedIn = false);
      return;
    }
    final profile = await SupabaseService.getProfile();
    if (mounted) {
      setState(() {
        _isLoggedIn = true;
        _userName = profile?['full_name'] ?? '';
        _userEmail = user.email ?? '';
        _avatarUrl = profile?['avatar_url'];
      });
    }
  }

  Future<void> _logout() async {
    if (!_isProcessing) {
      setState(() => _isProcessing = true);
      try {
        await SupabaseService.logout();
        if (!mounted) return;
        setState(() {
          _isLoggedIn = false;
          _userName = '';
          _userEmail = '';
          _avatarUrl = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Berhasil keluar dari akun'),
          backgroundColor: Color(0xFF3F72AF),
        ));
      } finally {
        if (mounted) setState(() => _isProcessing = false);
      }
    }
  }

  /// Pilih foto dari galeri, upload ke Supabase Storage
  Future<void> _pickAndUploadAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      maxHeight: 600,
      imageQuality: 80,
    );
    if (picked == null || !mounted) return;

    setState(() => _uploadingAvatar = true);
    try {
      final file = File(picked.path);
      final url = await SupabaseService.uploadAvatar(file);
      if (url != null) {
        // Simpan URL ke tabel profiles
        await SupabaseService.updateProfile(avatarUrl: url);
        if (mounted) setState(() => _avatarUrl = url);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Gagal upload foto: $e'),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) setState(() => _uploadingAvatar = false);
    }
  }

  void _showEditProfile() {
    final nameCtrl = TextEditingController(text: _userName);
    bool saving = false;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: Colors.white,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSS) => Padding(
        padding: EdgeInsets.only(
          left: 24, right: 24, top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          Row(children: [
            const Text('Edit Profil', style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF112D4E),
            )),
            const Spacer(),
            IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
          ]),
          const SizedBox(height: 16),

          // Avatar picker di dalam bottom sheet
          Center(
            child: GestureDetector(
              onTap: () async {
                Navigator.pop(ctx);
                await _pickAndUploadAvatar();
                // Buka kembali edit profil setelah upload
                if (mounted) _showEditProfile();
              },
              child: Stack(
                children: [
                  _buildAvatarWidget(size: 90, iconSize: 44),
                  if (_uploadingAvatar)
                    Container(
                      width: 90, height: 90,
                      decoration: const BoxDecoration(
                        color: Colors.black38, shape: BoxShape.circle,
                      ),
                      child: const Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                    ),
                  Positioned(
                    bottom: 0, right: 0,
                    child: Container(
                      width: 28, height: 28,
                      decoration: const BoxDecoration(color: Color(0xFF3F72AF), shape: BoxShape.circle),
                      child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text('Ketuk foto untuk mengganti', style: TextStyle(fontSize: 12, color: Color(0xFF3F72AF))),
          ),
          const SizedBox(height: 20),

          // Field nama
          const Text('Nama Lengkap', style: TextStyle(
            fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF112D4E),
          )),
          const SizedBox(height: 8),
          TextField(
            controller: nameCtrl,
            decoration: InputDecoration(
              hintText: 'Masukkan nama...',
              prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF3F72AF)),
              filled: true, fillColor: const Color(0xFFF9F7F7),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFDBE2EF)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFF3F72AF), width: 2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFDBE2EF)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Email: $_userEmail',
            style: TextStyle(fontSize: 13, color: const Color(0xFF112D4E).withOpacity(0.6)),
          ),
          const SizedBox(height: 20),

          // Tombol simpan nama
          SizedBox(width: double.infinity, child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3F72AF),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            onPressed: saving ? null : () async {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              setSS(() => saving = true);
              await SupabaseService.updateProfile(name: name);
              if (mounted) {
                setState(() => _userName = name);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Profil berhasil diperbarui'),
                  backgroundColor: Color(0xFF3F72AF),
                ));
              }
            },
            child: saving
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Simpan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
          )),
        ]),
      )),
    );
  }

  /// Widget avatar yang dipakai di profile card maupun bottom sheet
  Widget _buildAvatarWidget({double size = 70, double iconSize = 34}) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFDBE2EF),
        shape: BoxShape.circle,
        image: _avatarUrl != null
            ? DecorationImage(
                image: NetworkImage(_avatarUrl!),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: _avatarUrl == null
          ? Icon(Icons.person, size: iconSize, color: const Color(0xFF3F72AF))
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F7),
      body: SafeArea(child: Column(children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: const BoxDecoration(
            color: Color(0xFF112D4E),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(22),
              bottomRight: Radius.circular(22),
            ),
          ),
          child: Row(children: [
            Image.asset('assets/images/logo_mountrip.png', height: 40),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.notifications, color: Colors.white, size: 28),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotifikasiPage())),
            ),
          ]),
        ),
        Expanded(child: _isLoggedIn ? _buildLoggedIn() : _buildGuest()),
      ])),
    );
  }

  Widget _buildGuest() {
    return ListView(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24), children: [
      const SizedBox(height: 24),
      Center(child: Container(
        width: 140, height: 140,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF3F72AF), Color(0xFF112D4E)],
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.hiking, size: 70, color: Colors.white),
      )),
      const SizedBox(height: 36),
      const Text('Selamat Datang di mounTrip', style: TextStyle(
        fontSize: 26, fontWeight: FontWeight.w800, color: Color(0xFF112D4E),
      ), textAlign: TextAlign.center),
      const SizedBox(height: 16),
      const Text(
        'Jelajahi keindahan alam Indonesia. Login atau daftar untuk mengakses semua fitur.',
        style: TextStyle(fontSize: 15, color: Color(0xFF3F72AF), height: 1.5),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 44),
      SizedBox(width: double.infinity, child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3F72AF),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.symmetric(vertical: 18),
        ),
        onPressed: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => const LoginPage()),
        ).then((_) => _loadUser()),
        child: const Text('Masuk', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
      )),
      const SizedBox(height: 12),
      SizedBox(width: double.infinity, child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFF3F72AF), width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.symmetric(vertical: 18),
        ),
        onPressed: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => RegisterPage()),
        ).then((_) => _loadUser()),
        child: const Text('Daftar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF3F72AF))),
      )),
    ]);
  }

  Widget _buildLoggedIn() {
    return ListView(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24), children: [
      const SizedBox(height: 24),

      // Profile card
      GestureDetector(
        onTap: _showEditProfile,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(blurRadius: 14, offset: const Offset(0, 6), color: Colors.black.withOpacity(0.07))],
          ),
          child: Row(children: [
            // Avatar dengan loading indicator
            Stack(children: [
              _buildAvatarWidget(),
              if (_uploadingAvatar)
                Container(
                  width: 70, height: 70,
                  decoration: const BoxDecoration(color: Colors.black38, shape: BoxShape.circle),
                  child: const Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                ),
              Positioned(
                bottom: 0, right: 0,
                child: Container(
                  width: 22, height: 22,
                  decoration: const BoxDecoration(color: Color(0xFF3F72AF), shape: BoxShape.circle),
                  child: const Icon(Icons.edit, size: 13, color: Colors.white),
                ),
              ),
            ]),
            const SizedBox(width: 18),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                _userName.isEmpty ? 'Tambah Nama' : _userName,
                style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w800,
                  color: _userName.isEmpty ? Colors.grey : const Color(0xFF112D4E),
                ),
              ),
              const SizedBox(height: 6),
              Text(_userEmail, style: TextStyle(fontSize: 14, color: const Color(0xFF112D4E).withOpacity(0.75))),
              const SizedBox(height: 4),
              const Text('Ketuk untuk edit profil', style: TextStyle(fontSize: 11, color: Color(0xFF3F72AF))),
            ])),
            const Icon(Icons.chevron_right, color: Color(0xFF3F72AF)),
          ]),
        ),
      ),

      const SizedBox(height: 24),
      _sectionTitle('Pengaturan Akun'),
      const SizedBox(height: 12),
      _sectionCard(children: [
        _tile(icon: Icons.history, title: 'Riwayat Pendakian', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RiwayatPage()))),
        _divider(),
        _tile(icon: Icons.key, title: 'Kata Sandi', onTap: () {}),
        _divider(),
        const _TrackingSwitch(),
      ]),
      const SizedBox(height: 24),
      _sectionTitle('Informasi'),
      const SizedBox(height: 12),
      _sectionCard(children: [
        _tile(icon: Icons.privacy_tip_outlined, title: 'Kebijakan Privasi', onTap: () {}),
        _divider(),
        _tile(icon: Icons.article_outlined, title: 'Syarat dan Ketentuan', onTap: () {}),
        _divider(),
        _tile(icon: Icons.star_border, title: 'Beri Penilaian', onTap: () {}),
      ]),
      const SizedBox(height: 24),
      _sectionCard(children: [
        ListTile(
          leading: const Icon(Icons.logout, color: Color(0xFFF44336)),
          title: const Text('Keluar dari Akun', style: TextStyle(color: Color(0xFFF44336), fontWeight: FontWeight.w800, fontSize: 16)),
          trailing: const Text('v1.0.0', style: TextStyle(color: Colors.grey, fontSize: 13)),
          onTap: _logout,
        ),
      ]),
      const SizedBox(height: 40),
    ]);
  }

  Widget _sectionTitle(String t) => Text(t, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF112D4E)));
  Widget _sectionCard({required List<Widget> children}) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: [BoxShadow(blurRadius: 12, offset: const Offset(0, 5), color: Colors.black.withOpacity(0.06))],
    ),
    child: Column(children: children),
  );
  Widget _divider() => const Divider(height: 1, thickness: 1, color: Color(0xFFDBE2EF));
  Widget _tile({required IconData icon, required String title, required VoidCallback onTap}) => ListTile(
    leading: Icon(icon, color: const Color(0xFF3F72AF), size: 24),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF112D4E), fontSize: 16)),
    trailing: const Icon(Icons.chevron_right, color: Color(0xFF3F72AF), size: 22),
    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
    onTap: onTap,
  );
}

class _TrackingSwitch extends StatefulWidget {
  const _TrackingSwitch();
  @override
  State<_TrackingSwitch> createState() => _TrackingSwitchState();
}
class _TrackingSwitchState extends State<_TrackingSwitch> {
  bool _value = false;
  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      value: _value,
      onChanged: (v) => setState(() => _value = v),
      title: const Text('Tracking Pendaki', style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF112D4E), fontSize: 16)),
      secondary: const Icon(Icons.location_on, color: Color(0xFF3F72AF)),
      activeColor: const Color(0xFF3F72AF),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    );
  }
}