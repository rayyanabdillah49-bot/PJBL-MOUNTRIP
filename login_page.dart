import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../service/supabase_service.dart';
import 'home_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading    = false;
  bool _showPass   = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email    = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showError('Email dan kata sandi wajib diisi'); return;
    }
    if (!email.contains('@')) {
      _showError('Format email tidak valid'); return;
    }
    if (password.length < 6) {
      _showError('Kata sandi minimal 6 karakter'); return;
    }

    setState(() => _loading = true);
    try {
      await SupabaseService.login(email: email, password: password);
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

          // Back button
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF112D4E)),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
          ),

          const SizedBox(height: 24),

          // Logo
          Center(child: Image.asset('assets/images/logo_mount.png', height: 60)),
          const SizedBox(height: 32),

          // Title
          const Text('Selamat Datang', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF112D4E))),
          const SizedBox(height: 6),
          const Text('Masuk untuk melanjutkan petualanganmu', style: TextStyle(fontSize: 15, color: Colors.grey, height: 1.4)),

          const SizedBox(height: 36),

          // Email
          _label('Email'),
          const SizedBox(height: 8),
          _field(controller: _emailController, hint: 'contoh@email.com', icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),

          const SizedBox(height: 20),

          // Password
          _label('Kata Sandi'),
          const SizedBox(height: 8),
          TextField(
            controller: _passwordController,
            obscureText: !_showPass,
            decoration: InputDecoration(
              hintText: '••••••••',
              hintStyle: const TextStyle(color: Colors.black38),
              prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF3F72AF)),
              suffixIcon: IconButton(
                icon: Icon(_showPass ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                onPressed: () => setState(() => _showPass = !_showPass),
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFDBE2EF))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF3F72AF), width: 2)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFDBE2EF))),
            ),
          ),

          // Lupa password
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {},
              child: const Text('Lupa kata sandi?', style: TextStyle(color: Color(0xFF3F72AF), fontWeight: FontWeight.w600)),
            ),
          ),

          const SizedBox(height: 8),

          // Tombol masuk
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3F72AF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                padding: const EdgeInsets.symmetric(vertical: 18),
              ),
              onPressed: _loading ? null : _login,
              child: _loading
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Masuk', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ),

          const SizedBox(height: 24),

          // Daftar
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('Belum punya akun? ', style: TextStyle(color: Colors.grey, fontSize: 15)),
            GestureDetector(
              onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const RegisterPage())),
              child: const Text('Daftar Sekarang', style: TextStyle(color: Color(0xFF3F72AF), fontWeight: FontWeight.w700, fontSize: 15)),
            ),
          ]),

          const SizedBox(height: 40),
        ]),
      )),
    );
  }

  Widget _label(String text) => Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF112D4E)));

  Widget _field({required TextEditingController controller, required String hint, required IconData icon, TextInputType keyboardType = TextInputType.text}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black38),
        prefixIcon: Icon(icon, color: const Color(0xFF3F72AF)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFDBE2EF))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF3F72AF), width: 2)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFDBE2EF))),
      ),
    );
  }
}