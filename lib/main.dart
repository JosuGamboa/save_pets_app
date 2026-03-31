import 'package:flutter/material.dart';
import 'package:save_pets/pages/main_navigation.dart'; // <-- 1. IMPORTAMOS LA NUEVA BARRA

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Save Pets',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Usamos el azul oficial de tu paleta de React
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1976D2)),
        useMaterial3: true, // <-- 2. LA MAGIA MODERNA DE FLUTTER
      ),
      home:
          const MainNavigation(), // <-- 3. AHORA INICIA EN LA NAVEGACIÓN GLOBAL
    );
  }
}
