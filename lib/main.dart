import 'package:flutter/material.dart';
import 'package:save_pets/services/api_service.dart'; // 👈 Aquí está DBService
import 'package:save_pets/pages/login_page.dart';   // 👈 Arrancamos en LoginPage

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 👇 Conexión directa a PostgreSQL con tu contraseña root
  await DBService.connect();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Save Pets',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Usamos el azul oficial de tu paleta
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1976D2)),
        useMaterial3: true, // Flutter moderno
      ),
      // 👇 Ahora la app inicia en LoginPage
      home: const LoginPage(),
    );
  }
}
