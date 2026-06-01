import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../service/supabase_service.dart';
import 'login_page.dart';
import 'home_page.dart';

final _sb = Supabase.instance.client;

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController    = TextEditingController();
  final _emailController   = TextEditingController();
  final _passController    = TextEditingController();
  final _confirmController = TextEditingController();
  final _nikController     = TextEditingController();
  final _hpController      = TextEditingController();
  bool _loading   = false;
  bool _showPass  = false;
  bool _showPass2 = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passController.dispose();
    _confirmController.dispose();
    _nikController.dispose();
    _hpController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final name    = _nameController.text.trim();
    final email   = _emailController.text.trim();
    final pass    = _passController.text.trim();
    final confirm = _confirmController.text.trim();

    if (name.isEmpty)  { _showError('Nama lengkap wajib diisi'); return; }
    if (!email.contains('@')) { _showError('Format email tidak valid'); return; }
    if (_nikController.text.trim().length != 16) { _showError('NIK harus 16 digit'); return; }
    if (_hpController.text.trim().isEmpty) { _showError('No HP wajib diisi'); return; }
    if (pass.length < 6) { _showError('Kata sandi minimal 6 karakter'); return; }
    if (pass != confirm) { _showError('Konfirmasi kata sandi tidak cocok'); return; }

    setState(() => _loading = true);
    try {
      await SupabaseService.register(name: name, email: email, password: pass);
      await Future.delayed(const Duration(milliseconds: 500));
      await SupabaseService.updateProfile(name: name);
      await _sb.from('profiles').update({
        'nik': _nikController.text.trim(),
        'phone_number': _hpController.text.trim(),
      }).eq('id', SupabaseService.currentUser!.id);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const HomePage()), (r) => false);
    } on AuthException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Terjadi kesalahan, coba lagi');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: const Color(0xFFF44336),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F7),
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 20),

          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF112D4E)),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
          ),

          const SizedBox(height: 24),

          Center(child: Image.asset('assets/images/logo_mount.png', height: 60)),
          const SizedBox(height: 32),

          const Text('Buat Akun Baru', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))),
          const SizedBox(height: 6),
          const Text('Daftar dan mulai petualanganmu bersama mounTrip', style: TextStyle(fontSize: 15, color: Colors.grey, height: 1.4)),

          const SizedBox(height: 36),

          _label('Nama Lengkap'),
          const SizedBox(height: 8),
          _field(controller: _nameController, hint: 'Nama kamu', icon: Icons.person_outline, keyboardType: TextInputType.name),

          const SizedBox(height: 20),

          _label('Email'),
          const SizedBox(height: 8),
          _field(controller: _emailController, hint: 'contoh@email.com', icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),

          const SizedBox(height: 20),

          _label('NIK (16 digit)'),
          const SizedBox(height: 8),
          _field(controller: _nikController, hint: '3271XXXXXXXXXXXX', icon: Icons.badge_outlined, keyboardType: TextInputType.number, maxLength: 16),

          const SizedBox(height: 20),

          _label('No. HP / WhatsApp'),
          const SizedBox(height: 8),
          _field(controller: _hpController, hint: '08XXXXXXXXXX', icon: Icons.phone_outlined, keyboardType: TextInputType.phone),

          const SizedBox(height: 20),

          _label('Kata Sandi'),
          const SizedBox(height: 8),
          _passField(controller: _passController, hint: '••••••••', show: _showPass, onToggle: () => setState(() => _showPass = !_showPass)),

          const SizedBox(height: 20),

          _label('Konfirmasi Kata Sandi'),
          const SizedBox(height: 8),
          _passField(controller: _confirmController, hint: '••••••••', show: _showPass2, onToggle: () => setState(() => _showPass2 = !_showPass2)),

          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3F72AF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                padding: const EdgeInsets.symmetric(vertical: 18),
              ),
              onPressed: _loading ? null : _register,
              child: _loading
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Daftar Sekarang', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ),

          const SizedBox(height: 24),

          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('Sudah punya akun? ', style: TextStyle(color: Colors.grey, fontSize: 15)),
            GestureDetector(
              onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage())),
              child: const Text('Masuk', style: TextStyle(color: Color(0xFF3F72AF), fontWeight: FontWeight.w700, fontSize: 15)),
            ),
          ]),

          const SizedBox(height: 40),
        ]),
      )),
    );
  }

  Widget _label(String text) => Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF112D4E)));

  Widget _field({required TextEditingController controller, required String hint, required IconData icon, TextInputType keyboardType = TextInputType.text, int? maxLength}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLength: maxLength,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black38),
        prefixIcon: Icon(icon, color: const Color(0xFF3F72AF)),
        counterText: '',
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFDBE2EF))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF3F72AF), width: 2)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFDBE2EF))),
      ),
    );
  }

  Widget _passField({required TextEditingController controller, required String hint, required bool show, required VoidCallback onToggle}) {
    return TextField(
      controller: controller,
      obscureText: !show,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black38),
        prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF3F72AF)),
        suffixIcon: IconButton(icon: Icon(show ? Icons.visibility_off : Icons.visibility, color: Colors.grey), onPressed: onToggle),
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFDBE2EF))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF3F72AF), width: 2)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFDBE2EF))),
      ),
    );
  }
}