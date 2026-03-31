import 'package:flutter/material.dart';

// Importamos tus páginas
import 'home_page.dart';
import 'service_search_page.dart';
import 'pets_list_page.dart';
import 'chatbot_page.dart';
import 'scanner_page.dart'; // <-- Importamos la nueva página

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  // Lista de pantallas rotativas
  final List<Widget> _pages = [
    const HomePage(),
    const ServiceSearchPage(),
    const ScannerPage(), // <-- NUESTRA PANTALLA EN EL CENTRO (Índice 2)
    PetsListPage(),
    ChatbotPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFF1976D2).withOpacity(0.2),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: Color(0xFF1976D2)),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map, color: Color(0xFF1976D2)),
            label: 'Mapa',
          ),
          // --- NUEVA PESTAÑA CENTRAL PARA EL ESCÁNER ---
          NavigationDestination(
            icon: Icon(Icons.camera_enhance_outlined),
            selectedIcon: Icon(
              Icons.camera_enhance_rounded,
              color: Color(0xFF1976D2),
            ),
            label: 'Escáner',
          ),
          NavigationDestination(
            icon: Icon(Icons.pets_outlined),
            selectedIcon: Icon(Icons.pets, color: Color(0xFF1976D2)),
            label: 'Mascotas',
          ),
          NavigationDestination(
            icon: Icon(Icons.smart_toy_outlined),
            selectedIcon: Icon(Icons.smart_toy, color: Color(0xFF1976D2)),
            label: 'Chat IA',
          ),
        ],
      ),
    );
  }
}
