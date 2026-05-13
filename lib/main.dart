import 'package:adopcionesdb/model/class/splashscreen.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://xdhxgxsontejytsdpjen.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhkaHhneHNvbnRlanl0c2RwamVuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ0NTU0NzMsImV4cCI6MjA5MDAzMTQ3M30.2z8_MQZ2O1YWJZUi02Gv8ayzEbKi_Zg-i3XvoHAfgUI', // ← Cámbiala por la que empieza con eyJ... de Supabase → Settings → API
  );
  runApp(const AdopcionesApp());
}

class AdopcionesApp extends StatelessWidget {
  const AdopcionesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Adopta y deja una huella',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFF6C63FF)),
        fontFamily: 'Roboto',
      ),
      home: const SplashScreen(),
    );
  }
}
