import 'package:flutter/material.dart';
import 'service_detail_page.dart'; // <-- ¡AQUÍ CONECTAMOS CON TU NUEVA PANTALLA!

class ServiceSearchPage extends StatefulWidget {
  const ServiceSearchPage({super.key});

  @override
  State<ServiceSearchPage> createState() => _ServiceSearchPageState();
}

class _ServiceSearchPageState extends State<ServiceSearchPage> {
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> allServices = [
    {
      'name': 'Centro de Belleza Pet Glam',
      'tipo': 'Peluquería y Boutique', // Actualizado
      'rating': 4.6,
      'opinions': ['¡Muy buen servicio!', 'Trataron excelente a mi perrito.'],
      'location': 'Av. América #123',
      'latitude': -17.3847,
      'longitude': -66.1519,
      'color': Colors.blueAccent,
      'icono': Icons.content_cut_rounded,
      // 👇 CATÁLOGO DE PRODUCTOS (CON CATEGORÍAS)
      'productos': [
        {
          'nombre': 'Camiseta Rayas Azul',
          'precio': 85.00,
          'imagen': Icons.checkroom,
          'categoria': 'Ropa',
        },
        {
          'nombre': 'Chubasquero Amarillo',
          'precio': 120.00,
          'imagen': Icons.umbrella,
          'categoria': 'Ropa',
        },
        {
          'nombre': 'Collar de Cuero',
          'precio': 45.00,
          'imagen': Icons.pets,
          'categoria': 'Accesorios',
        },
        {
          'nombre': 'Corbata Elegante',
          'precio': 30.00,
          'imagen': Icons.dry_cleaning,
          'categoria': 'Accesorios',
        },
        {
          'nombre': 'Pelota Mordedora',
          'precio': 25.00,
          'imagen': Icons.sports_baseball,
          'categoria': 'Juguetes',
        },
      ],
    },
    {
      'name': 'Guardería Happy Paws',
      'tipo': 'Guardería',
      'rating': 4.8,
      'opinions': ['Excelente cuidado.', 'El ambiente es muy limpio y seguro.'],
      'location': 'Av. Circunvalación #456',
      'latitude': -17.3750,
      'longitude': -66.1620,
      'color': Colors.green,
      'icono': Icons.pets_rounded,
      // Este local no tiene 'productos' configurados (¡y está bien, así pruebas que la tienda se oculta sola!)
    },
    {
      'name': 'Peluditos Spa',
      'tipo': 'Estética',
      'rating': 4.4,
      'opinions': [
        'Mi gato quedó hermoso.',
        'El personal es muy paciente y amable.',
      ],
      'location': 'Calle Tarija #789',
      'latitude': -17.3920,
      'longitude': -66.1450,
      'color': Colors.purpleAccent,
      'icono': Icons.spa_rounded,
    },
  ];

  List<Map<String, dynamic>> filteredServices = [];

  @override
  void initState() {
    super.initState();
    filteredServices = allServices;
  }

  void _filterServices(String query) {
    final results =
        allServices.where((service) {
          return service['name'].toLowerCase().contains(query.toLowerCase());
        }).toList();

    setState(() {
      filteredServices = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Fondo moderno
      appBar: AppBar(
        title: const Text(
          'Buscar Servicios',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Image.asset(
              'assets/images/LOGO-FUNDACION-UNIFRANZ.png',
              height: 40,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Barra de Búsqueda Flotante
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            color: Colors.white,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _filterServices,
                decoration: const InputDecoration(
                  hintText: 'Ej. Guardería, Peluquería...',
                  prefixIcon: Icon(Icons.search_rounded, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),

          // Lista de Resultados
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredServices.length,
              itemBuilder: (context, index) {
                final service = filteredServices[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(10),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      // --- ¡AQUÍ ESTÁ LA MAGIA DE LA NAVEGACIÓN! ---
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) =>
                                    ServiceDetailPage(service: service),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: (service['color'] as Color)
                                  .withAlpha(30),
                              radius: 24,
                              child: Icon(
                                service['icono'],
                                color: service['color'],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    service['name'],
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on_rounded,
                                        color: Colors.grey,
                                        size: 14,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          service['location'],
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 13,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      color: Colors.orange,
                                      size: 18,
                                    ),
                                    Text(
                                      ' ${service['rating']}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: Colors.grey,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
