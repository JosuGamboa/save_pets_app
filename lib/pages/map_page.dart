import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart'; // <-- ¡AQUÍ ESTABA EL DETALLE!

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  LatLng? _currentLocation;
  final MapController _mapController = MapController();

  // Lista de servicios ficticios cercanos
  final List<Map<String, dynamic>> _servicios = [
    {
      "nombre": "Veterinaria San Francisco",
      "tipo": "veterinaria",
      "ubicacion": const LatLng(-17.3890, -66.1550),
      "color": Colors.redAccent,
      "icono": Icons.medical_services_rounded,
    },
    {
      "nombre": "Peluquería Doggy Style",
      "tipo": "peluqueria",
      "ubicacion": const LatLng(-17.3980, -66.1600),
      "color": Colors.blueAccent,
      "icono": Icons.content_cut_rounded,
    },
    {
      "nombre": "Guardería Happy Pet",
      "tipo": "guarderia",
      "ubicacion": const LatLng(-17.3950, -66.1500),
      "color": Colors.green,
      "icono": Icons.pets_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  // Lógica del GPS
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        return;
      }
    }

    Position position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );

    setState(() {
      _currentLocation = LatLng(position.latitude, position.longitude);
    });
  }

  // Tarjeta interactiva
  void _mostrarDetalles(Map<String, dynamic> servicio) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                backgroundColor: (servicio['color'] as Color).withAlpha(50),
                radius: 30,
                child: Icon(
                  servicio['icono'],
                  color: servicio['color'],
                  size: 30,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                servicio['nombre'],
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Chip(
                label: Text(servicio['tipo'].toUpperCase()),
                backgroundColor: (servicio['color'] as Color).withAlpha(25),
                labelStyle: TextStyle(
                  color: servicio['color'],
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.directions),
                  label: const Text("Trazar Ruta (Próximamente)"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1976D2),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Directorio de Servicios',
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
      body:
          _currentLocation == null
              ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Color(0xFF1976D2)),
                    SizedBox(height: 16),
                    Text(
                      "Buscando tu ubicación...",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              )
              : Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _currentLocation!,
                      initialZoom: 14.5,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                        subdomains: const ['a', 'b', 'c'],
                        userAgentPackageName: 'com.savepets.app',
                      ),
                      MarkerLayer(
                        markers: [
                          // Tu ubicación GPS
                          Marker(
                            point: _currentLocation!,
                            width: 80,
                            height: 80,
                            child: const Icon(
                              Icons.person_pin_circle,
                              color: Color(0xFF1976D2),
                              size: 50,
                            ),
                          ),

                          // Negocios cercanos
                          ..._servicios.map((servicio) {
                            return Marker(
                              point: servicio['ubicacion'],
                              width: 50,
                              height: 50,
                              child: GestureDetector(
                                onTap: () => _mostrarDetalles(servicio),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withAlpha(50),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    servicio['icono'],
                                    color: servicio['color'],
                                    size: 28,
                                  ),
                                ),
                              ),
                            );
                          }), // <-- Se quitó el .toList() innecesario
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    bottom: 24,
                    right: 24,
                    child: FloatingActionButton(
                      backgroundColor: const Color(0xFF1976D2),
                      foregroundColor: Colors.white,
                      child: const Icon(Icons.my_location),
                      onPressed: () {
                        _mapController.move(_currentLocation!, 14.5);
                      },
                    ),
                  ),
                ],
              ),
    );
  }
}
