import 'package:flutter/material.dart';
import 'register_pet_page.dart';
import 'care_page.dart';
import 'nutrition_page.dart';
import 'pets_list_page.dart';
import 'chatbot_page.dart';
import 'service_search_page.dart';
import 'reminder_page.dart';
import 'scanner_page.dart'; // <-- ¡NUESTRA NUEVA PANTALLA!

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. HEADER (Saludo y Logo)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '¡Hola, Dog Lover! 👋',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          '¿Qué haremos hoy?',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      height: 50,
                      width: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/images/LOGO-FUNDACION-UNIFRANZ.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // 2. BANNER PRINCIPAL
                GestureDetector(
                  onTap:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ChatbotPage()),
                      ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1976D2), Color(0xFF4FC3F7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1976D2).withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'IA Gemini Integrada',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Resuelve dudas de\ntu mascota 25/8',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.smart_toy_rounded,
                          size: 80,
                          color: Colors.white70,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // 3. SECCIÓN DE ACCIONES RÁPIDAS
                const Text(
                  'Servicios Principales',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 16),

                // Grid estilo moderno
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.1,
                  children: [
                    // --- NUEVA TARJETA DEL ESCÁNER IA ---
                    _buildModernCard(
                      context,
                      title: 'Escáner IA',
                      subtitle: 'Prueba de Estilos',
                      imagePath:
                          'assets/images/escaner.png', // Ponle una imagen tuya después si quieres
                      icon: Icons.camera_enhance_rounded,
                      color: const Color(0xFF00ACC1), // Un color Cyan bonito
                      page: const ScannerPage(),
                    ),
                    _buildModernCard(
                      context,
                      title: 'Directorio',
                      subtitle: 'Mapa y centros',
                      imagePath: 'assets/images/mapa.png',
                      icon: Icons.map_rounded,
                      color: const Color(0xFFF57C00),
                      page: const ServiceSearchPage(),
                    ),
                    _buildModernCard(
                      context,
                      title: 'Mis Mascotas',
                      subtitle: 'Perfiles clínicos',
                      imagePath: 'assets/images/mascotas.png',
                      icon: Icons.pets_rounded,
                      color: const Color(0xFF43A047),
                      page: PetsListPage(),
                    ),
                    _buildModernCard(
                      context,
                      title: 'Recordatorios',
                      subtitle: 'Vacunas y citas',
                      imagePath: 'assets/images/recordatorio.png',
                      icon: Icons.edit_calendar_rounded,
                      color: const Color(0xFF8E24AA),
                      page: ReminderPage(),
                    ),
                    _buildModernCard(
                      context,
                      title: 'Registrar',
                      subtitle: 'Nueva mascota',
                      imagePath: 'assets/images/registro.png',
                      icon: Icons.add_circle_outline_rounded,
                      color: const Color(0xFF1E88E5),
                      page: RegisterPetPage(),
                    ),
                    _buildModernCard(
                      context,
                      title: 'Cuidado',
                      subtitle: 'Higiene y salud',
                      imagePath: 'assets/images/cuidado.png',
                      icon: Icons.medical_services_rounded,
                      color: const Color(0xFFE53935),
                      page: CarePage(),
                    ),
                    _buildModernCard(
                      context,
                      title: 'Nutrición',
                      subtitle: 'Dietas y peso',
                      imagePath: 'assets/images/nutricion.png',
                      icon: Icons.restaurant_rounded,
                      color: const Color(0xFFFDD835),
                      page: NutritionPage(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // WIDGET REUTILIZABLE PARA LAS TARJETAS
  Widget _buildModernCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String imagePath,
    required IconData icon,
    required Color color,
    required Widget page,
  }) {
    return GestureDetector(
      onTap:
          () =>
              Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const Spacer(),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
