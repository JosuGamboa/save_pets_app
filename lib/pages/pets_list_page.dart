import 'package:flutter/material.dart';
import '../services/api_service.dart'; // Importamos tu API

class PetsListPage extends StatefulWidget {
  const PetsListPage({super.key});

  @override
  State<PetsListPage> createState() => _PetsListPageState();
}

class _PetsListPageState extends State<PetsListPage> {
  // Esta variable guardará la "promesa" de los datos que vienen de Python
  late Future<List<dynamic>> _listaMascotas;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  // Función para llamar a la API
  void _cargarDatos() {
    setState(() {
      _listaMascotas = ApiService.obtenerMascotas();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Fondo moderno
      appBar: AppBar(
        title: const Text(
          'Mascotas Registradas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF1976D2)),
            onPressed: _cargarDatos, // Botón para recargar la lista
          ),
        ],
      ),
      // El FutureBuilder maneja los 3 estados: Cargando, Error, y Éxito
      body: FutureBuilder<List<dynamic>>(
        future: _listaMascotas,
        builder: (context, snapshot) {
          // 1. ESTADO: Cargando
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF1976D2)),
            );
          }

          // 2. ESTADO: Error (Ej. Servidor apagado)
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'Error de conexión.\n¿Está encendido el Backend?',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                ],
              ),
            );
          }

          // 3. ESTADO: Éxito (Pero la base de datos está vacía)
          final mascotas = snapshot.data!;
          if (mascotas.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.pets, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'No hay mascotas registradas aún.',
                    style: TextStyle(color: Colors.grey[600], fontSize: 18),
                  ),
                ],
              ),
            );
          }

          // 4. ESTADO: Éxito (Dibujamos la lista con datos reales)
          return RefreshIndicator(
            onRefresh: () async => _cargarDatos(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: mascotas.length,
              itemBuilder: (context, index) {
                final mascota = mascotas[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1976D2).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.pets, color: Color(0xFF1976D2)),
                    ),
                    title: Text(
                      mascota['nombre_mascota'] ?? 'Sin nombre',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        'Dueño: ${mascota['nombre_completo']}\nCorreo: ${mascota['correo']}',
                        style: TextStyle(color: Colors.grey[600], height: 1.4),
                      ),
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
