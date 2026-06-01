import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'pages/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://jzsizvnylvamqsoqnnmf.supabase.co',       // ganti dengan Project URL kamu
    anonKey: 'sb_publishable_wHoVil0yIFww6yBusiIuCA_-3G0J1DI',                        // ganti dengan anon public key kamu
  );

  runApp(const MyApp());
}

// Helper global agar mudah akses client Supabase di mana saja
final supabase = Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashPage(),
    );
  }
}