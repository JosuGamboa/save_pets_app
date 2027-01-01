import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:image_picker/image_picker.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:save_pets/services/gemini_http_service.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';

class ServiceDetailPage extends StatefulWidget {
  final Map<String, dynamic> service;

  const ServiceDetailPage({super.key, required this.service});

  @override
  State<ServiceDetailPage> createState() => _ServiceDetailPageState();
}

class _ServiceDetailPageState extends State<ServiceDetailPage> {
  // mapa de imagenes
  final Map<String, List<Map<String, dynamic>>> ropaPorProducto = {
    'Camisa': [
      {'color': Colors.grey, 'imagen': 'assets/images/camisa_gris_oscuro.webp'},
      {'color': Colors.grey, 'imagen': 'assets/images/camisa_gris.webp'},
      {'color': Colors.red, 'imagen': 'assets/images/camisa_guinda.webp'},
    ],
    'Buzo': [
      {'color': Colors.blue, 'imagen': 'assets/images/buzo_azul.webp'},
      {'color': Colors.black, 'imagen': 'assets/images/buzo_gris_oscuro.webp'},
      {
        'color': Colors.green,
        'imagen': 'assets/images/buzo_verde_militar.webp',
      },
    ],
    'Impermeable': [
      {
        'color': Colors.yellow,
        'imagen': 'assets/images/impermeable_amarillo.jpg',
      },
      {'color': Colors.red, 'imagen': 'assets/images/impermeable_rojo.jpg'},
      {'color': Colors.green, 'imagen': 'assets/images/impermeable_verde.jpg'},
    ],
    'Collar': [
      {'color': Colors.blue, 'imagen': 'assets/images/collar_azul.webp'},
      {'color': Colors.pink, 'imagen': 'assets/images/collar_fucsia.webp'},
      {'color': Colors.yellow, 'imagen': 'assets/images/collar_amarillo.webp'},
    ],
    'Corbata': [
      {'color': Colors.black, 'imagen': 'assets/images/corbata_negra.jpg'},
      {'color': Colors.red, 'imagen': 'assets/images/corbata_roja.jpg'},
    ],
    'Pelota': [
      {'color': Colors.blue, 'imagen': 'assets/images/pelota_azul.webp'},
      {'color': Colors.pink, 'imagen': 'assets/images/pelota_rosa.webp'},
    ],
  };

  String _detectarTipoProducto(String nombre) {
    final texto = nombre.toLowerCase();
    if (texto.contains('camisa')) return 'Camisa';
    if (texto.contains('buzo')) return 'Buzo';
    if (texto.contains('impermeable')) return 'Impermeable';
    if (texto.contains('collar')) return 'Collar';
    if (texto.contains('corbata')) return 'Corbata';
    if (texto.contains('pelota')) return 'Pelota';
    return 'Camisa';
  }

  List<String> _obtenerTallasProducto(String nombre) {
    if (nombre.toLowerCase().contains('abrigo')) {
      return ['S', 'M', 'L'];
    }
    return ['XS', 'S', 'M', 'L', 'XL'];
  }

  String _obtenerTagProducto(String nombre) {
    if (nombre.toLowerCase().contains('abrigo')) return 'POPULAR';
    if (nombre.toLowerCase().contains('vestido')) return 'NEW';
    return 'TREND';
  }

  // --- VARIABLES ---
  int _currentRating = 0;
  final TextEditingController _commentController = TextEditingController();
  late double _displayRating;

  String _categoriaSeleccionada = 'Todo';
  final List<String> _categorias = ['Todo', 'Ropa', 'Accesorios', 'Juguetes'];

  int _cantidadCarrito = 0;
  double _totalCarrito = 0.0;

  final ImagePicker _picker = ImagePicker();
  late WebSocketChannel _channel;
  List<Map<String, dynamic>> _productosLocal = [];

  @override
  void initState() {
    super.initState();
    _displayRating = (widget.service['rating'] as num).toDouble();
    _productosLocal = List<Map<String, dynamic>>.from(
      widget.service['productos'] ?? [],
    );

    _channel = WebSocketChannel.connect(
      Uri.parse('ws://192.168.0.8:8000/ws/productos'),
    );

    _channel.stream.listen((mensaje) {
      final nuevoProducto = jsonDecode(mensaje);
      if (mounted) {
        setState(() {
          _productosLocal.insert(0, {
            'nombre': nuevoProducto['nombre'],
            'precio': nuevoProducto['precio'],
            'categoria': nuevoProducto['categoria'],
            'imagen': Icons.checkroom_rounded,
          });
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('¡Nuevo ingreso!: ${nuevoProducto['nombre']} 🎉'),
            backgroundColor: Colors.blue[800],
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  void _agregarAlCarrito(double precio) {
    setState(() {
      _cantidadCarrito++;
      _totalCarrito += precio;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Producto añadido al carrito 🛒'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _enviarResena() {
    if (_currentRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, selecciona al menos una estrella ⭐'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      if (_commentController.text.trim().isNotEmpty) {
        widget.service['opinions'].insert(0, _commentController.text.trim());
      }
      double totalStarsAnteriores = _displayRating * 10;
      double nuevoPromedio = (totalStarsAnteriores + _currentRating) / 11;
      _displayRating = double.parse(nuevoPromedio.toStringAsFixed(1));
      widget.service['rating'] = _displayRating;
      _currentRating = 0;
      _commentController.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('¡Gracias por calificar! 🐾'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    _channel.sink.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color mainColor = widget.service['color'] ?? const Color(0xFF1976D2);
    final IconData mainIcon = widget.service['icono'] ?? Icons.pets_rounded;

    final List<Map<String, dynamic>> productosFiltrados =
        _categoriaSeleccionada == 'Todo'
            ? _productosLocal
            : _productosLocal
                .where((p) => p['categoria'] == _categoriaSeleccionada)
                .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Detalles',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Image.asset(
              'assets/images/LOGO-FUNDACION-UNIFRANZ.png',
              height: 35,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. CABECERA PREMIUM ---
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [mainColor, mainColor.withAlpha(200)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: mainColor.withAlpha(80),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(mainIcon, size: 40, color: mainColor),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.service['name'],
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(50),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Colors.amber,
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$_displayRating',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (widget.service['tipo'] != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(50),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            widget.service['tipo'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: Colors.white70,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.service['location'] ?? 'Ubicación no disponible',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // --- 2. EL CATÁLOGO Y PROBADOR VIRTUAL ---
            if (_productosLocal.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.withAlpha(20),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.orange.withAlpha(50)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            color: Colors.orange,
                            size: 32,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Probador Virtual Mágico ✨',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.orange,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '¿No sabes cómo le quedará? Toca el botón "Probar IA" en cualquier prenda y descúbrelo.',
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Ropa y Accesorios',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 16),

                    SizedBox(
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _categorias.length,
                        itemBuilder: (context, index) {
                          final categoria = _categorias[index];
                          final isSelected =
                              _categoriaSeleccionada == categoria;
                          return GestureDetector(
                            onTap:
                                () => setState(
                                  () => _categoriaSeleccionada = categoria,
                                ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(right: 12),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    isSelected
                                        ? const Color(0xFF1E293B)
                                        : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color:
                                      isSelected
                                          ? const Color(0xFF1E293B)
                                          : Colors.grey.shade300,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  categoria,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color:
                                        isSelected
                                            ? Colors.white
                                            : Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),

                    productosFiltrados.isEmpty
                        ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Text(
                              'No hay productos aquí 🐶',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        )
                        : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                childAspectRatio: 0.45,
                              ),
                          itemCount: productosFiltrados.length,
                          itemBuilder:
                              (context, index) => _buildProductoCard(
                                productosFiltrados[index],
                                context,
                              ),
                        ),
                  ],
                ),
              ),

            // --- 3. SECCIÓN DE RESEÑAS ---
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '¿Qué te pareció este lugar?',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return GestureDetector(
                          onTap:
                              () => setState(() => _currentRating = index + 1),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4.0,
                            ),
                            child: AnimatedScale(
                              scale: _currentRating > index ? 1.2 : 1.0,
                              duration: const Duration(milliseconds: 200),
                              child: Icon(
                                index < _currentRating
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                color: Colors.orange,
                                size: 36,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _commentController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: 'Escribe un comentario (Opcional)...',
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _enviarResena,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: mainColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Enviar Calificación',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // OPINIONES EXISTENTES
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Reseñas de Clientes',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  ...widget.service['opinions']
                      .map<Widget>(
                        (opinion) => Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.format_quote_rounded,
                                color: mainColor.withAlpha(100),
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  opinion,
                                  style: TextStyle(
                                    color: Colors.grey[800],
                                    fontStyle: FontStyle.italic,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),

      // --- BOTONERA INFERIOR ---
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_cantidadCarrito > 0)
            Container(
              margin: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(40),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$_cantidadCarrito',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const Text(
                    'Ver Carrito',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'Bs. ${_totalCarrito.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.all(20),
            child: ElevatedButton.icon(
              onPressed: () => _showMap(context, mainColor),
              icon: const Icon(Icons.map_rounded),
              label: const Text(
                'Ver Ubicación en Mapa',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: mainColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductoCard(
    Map<String, dynamic> producto,
    BuildContext context,
  ) {
    ValueNotifier<int> colorSeleccionado = ValueNotifier(0);
    ValueNotifier<int> tallaSeleccionada = ValueNotifier(2);

    final tipo = _detectarTipoProducto(producto['nombre']);
    final variantes = ropaPorProducto[tipo]!;
    final colores = variantes.map<Color>((e) => e['color'] as Color).toList();
    final tallas = _obtenerTallasProducto(producto['nombre']);
    final tag = _obtenerTagProducto(producto['nombre']);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: [Colors.white, colores[0].withAlpha(15)],
        ),
        boxShadow: [
          BoxShadow(
            color: colores[0].withAlpha(40),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: ValueListenableBuilder(
                        valueListenable: colorSeleccionado,
                        builder: (context, value, child) {
                          final imagenActual = variantes[value]['imagen'];
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 110,
                            height: 110,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colores[value].withAlpha(30),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.asset(
                                  imagenActual,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    producto['nombre'],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Bs ${producto['precio']}',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 🔥 CORRECCIÓN DEL OVERFLOW: Envolver colores en SingleChildScrollView
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: List.generate(colores.length, (index) {
                        return ValueListenableBuilder(
                          valueListenable: colorSeleccionado,
                          builder: (context, value, child) {
                            final selected = value == index;
                            return GestureDetector(
                              onTap: () => colorSeleccionado.value = index,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                margin: const EdgeInsets.only(right: 8),
                                width: selected ? 26 : 20,
                                height: selected ? 26 : 20,
                                decoration: BoxDecoration(
                                  color: colores[index],
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color:
                                        selected
                                            ? Colors.black
                                            : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      }),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 🔥 CORRECCIÓN DEL OVERFLOW: Envolver tallas en SingleChildScrollView
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: List.generate(tallas.length, (index) {
                        return ValueListenableBuilder(
                          valueListenable: tallaSeleccionada,
                          builder: (context, value, child) {
                            final selected = value == index;
                            return GestureDetector(
                              onTap: () => tallaSeleccionada.value = index,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      selected
                                          ? Colors.deepPurple
                                          : Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  tallas[index],
                                  style: TextStyle(
                                    color:
                                        selected ? Colors.white : Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      }),
                    ),
                  ),

                  const SizedBox(height: 16),
                  ValueListenableBuilder(
                    valueListenable: colorSeleccionado,
                    builder: (context, colorIndex, child) {
                      return Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                foregroundColor: Colors.white,
                              ),
                              onPressed:
                                  () => _abrirProbadorVirtual(
                                    context,
                                    producto,
                                    colorIndex,
                                    variantes,
                                  ),
                              child: const Icon(Icons.auto_awesome),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1E293B),
                                foregroundColor: Colors.white,
                              ),
                              onPressed:
                                  () => _agregarAlCarrito(
                                    producto['precio'].toDouble(),
                                  ),
                              icon: const Icon(Icons.shopping_bag_outlined),
                              label: const Text('Agregar'),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showMap(BuildContext context, Color color) {
    final lat = widget.service['latitude'];
    final lng = widget.service['longitude'];
    showDialog(
      context: context,
      builder:
          (_) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  color: color,
                  width: double.infinity,
                  child: Text(
                    'Ubicación: ${widget.service['name']}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                SizedBox(
                  height: 300,
                  width: double.infinity,
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: LatLng(lat, lng),
                      initialZoom: 16.0,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                        subdomains: const ['a', 'b', 'c'],
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(lat, lng),
                            width: 60,
                            height: 60,
                            child: Icon(
                              Icons.location_on,
                              color: color,
                              size: 50,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cerrar Mapa',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  void _abrirProbadorVirtual(
    BuildContext context,
    Map<String, dynamic> producto,
    int indiceInicial,
    List<Map<String, dynamic>> variantes,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    color: Colors.orange,
                    size: 28,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Probador Virtual IA',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[900],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Sube una foto clara y de frente de tu mascota para probarle:\n"${producto['nombre']}"',
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildOpcionFoto(
                    icono: Icons.camera_alt_rounded,
                    texto: 'Tomar Foto',
                    color: Colors.orange,
                    onTap: () async {
                      Navigator.pop(context);
                      try {
                        final XFile? photo = await _picker.pickImage(
                          source: ImageSource.camera,
                          imageQuality: 80,
                        );
                        if (photo != null)
                          _enviarAInteligenciaArtificial(
                            photo,
                            producto,
                            indiceInicial,
                            variantes,
                          );
                      } catch (e) {}
                    },
                  ),
                  _buildOpcionFoto(
                    icono: Icons.photo_library_rounded,
                    texto: 'Mi Galería',
                    color: const Color(0xFF1976D2),
                    onTap: () async {
                      Navigator.pop(context);
                      try {
                        final XFile? image = await _picker.pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 80,
                        );
                        if (image != null)
                          _enviarAInteligenciaArtificial(
                            image,
                            producto,
                            indiceInicial,
                            variantes,
                          );
                      } catch (e) {}
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  // --- CONEXIÓN FRONTEND -> BACKEND IA ---
  Future<void> _enviarAInteligenciaArtificial(
    XFile imagenFile,
    Map<String, dynamic> producto,
    int indiceInicial,
    List<Map<String, dynamic>> variantes,
  ) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Colors.orange),
              SizedBox(height: 16),
              Text(
                "La IA está analizando a tu mascota y aplicándole la ropa... 🪄\n\nPor favor espera.",
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );

    try {
      Uint8List petBytes;
      if (kIsWeb) {
        petBytes = await imagenFile.readAsBytes();
      } else {
        petBytes = await File(imagenFile.path).readAsBytes();
      }

      String assetPath = variantes[indiceInicial]['imagen'];
      ByteData assetData = await rootBundle.load(assetPath);
      Uint8List ropaBytes = assetData.buffer.asUint8List();
      String extension = assetPath.split('.').last;

      final resultadoBase64 = await GeminiHttpService.generateVirtualTryOn(
        nombreProducto: producto['nombre'],
        petImageBytes: petBytes,
        prendaImageBytes: ropaBytes,
        prendaExtension: extension,
      );

      if (mounted) Navigator.pop(context); // Cierra el loading

      if (resultadoBase64 != null) {
        Uint8List imageFinalBytes = base64Decode(resultadoBase64);
        if (mounted) {
          // ABRIMOS EL DIALOG INTERACTIVO
          _mostrarResultadoInteractivo(
            imageFinalBytes,
            petBytes,
            producto,
            variantes,
            indiceInicial,
          );
        }
      } else {
        // 🔥 AQUÍ MANEJAMOS EL RECHAZO DEL CLASIFICADOR
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                '⚠️ Imagen no válida. Asegúrate de subir la foto de un PERRO o GATO.',
              ),
              backgroundColor: Colors.redAccent,
              duration: Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // --- EL NUEVO DIALOG MÁGICO CON CACHÉ Y DESCARGA ---
  void _mostrarResultadoInteractivo(
    Uint8List initialImageBytes,
    Uint8List originalPetBytes,
    Map<String, dynamic> producto,
    List<Map<String, dynamic>> variantes,
    int indiceInicial,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        // Variables locales para el estado de ESTA ventana
        Uint8List currentImageBytes = initialImageBytes;
        int currentIndex = indiceInicial;
        bool isGeneratingNew = false;
        bool isDownloading = false; // 🔥 NUEVO: Para el botón de descarga

        // EL CACHÉ (Memoria temporal de imágenes)
        Map<int, Uint8List> imagenesGeneradas = {
          indiceInicial: initialImageBytes,
        };

        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    color: Colors.orange,
                    width: double.infinity,
                    child: const Text(
                      '¡Magia Completada! ✨',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),

                  // ÁREA DE LA IMAGEN (Con efecto de carga)
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Image.memory(
                        currentImageBytes,
                        fit: BoxFit.contain,
                        height: 300,
                        width: double.infinity,
                      ),
                      if (isGeneratingNew)
                        Container(
                          height: 300,
                          width: double.infinity,
                          color: Colors.white.withAlpha(180),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(color: Colors.orange),
                              SizedBox(height: 12),
                              Text(
                                "Generando nuevo color...",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text(
                          'Así se vería con:\n${producto['nombre']}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // LOS BOTONES DE COLORES DENTRO DEL DIALOG
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(variantes.length, (index) {
                            final color = variantes[index]['color'] as Color;
                            final selected = currentIndex == index;

                            return GestureDetector(
                              onTap: () async {
                                if (selected || isGeneratingNew) return;

                                // Si está en caché, la mostramos al instante
                                if (imagenesGeneradas.containsKey(index)) {
                                  setStateDialog(() {
                                    currentIndex = index;
                                    currentImageBytes =
                                        imagenesGeneradas[index]!;
                                  });
                                  return;
                                }

                                // Si no está en caché, la generamos
                                setStateDialog(() {
                                  currentIndex = index;
                                  isGeneratingNew = true;
                                });

                                try {
                                  String newAssetPath =
                                      variantes[index]['imagen'];
                                  ByteData assetData = await rootBundle.load(
                                    newAssetPath,
                                  );
                                  Uint8List newRopaBytes =
                                      assetData.buffer.asUint8List();
                                  String extension =
                                      newAssetPath.split('.').last;

                                  final newBase64 =
                                      await GeminiHttpService.generateVirtualTryOn(
                                        nombreProducto: producto['nombre'],
                                        petImageBytes: originalPetBytes,
                                        prendaImageBytes: newRopaBytes,
                                        prendaExtension: extension,
                                      );

                                  if (newBase64 != null) {
                                    final nuevaImagen = base64Decode(newBase64);
                                    setStateDialog(() {
                                      currentImageBytes = nuevaImagen;
                                      imagenesGeneradas[index] = nuevaImagen;
                                      isGeneratingNew = false;
                                    });
                                  } else {
                                    throw Exception("Error de IA");
                                  }
                                } catch (e) {
                                  setStateDialog(() => isGeneratingNew = false);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Error al cambiar color'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                width: selected ? 32 : 24,
                                height: selected ? 32 : 24,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color:
                                        selected
                                            ? Colors.black
                                            : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),

                  // 🔥 NUEVO: BOTONERA DE DESCARGA Y CERRAR
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // BOTÓN DE DESCARGA
                        TextButton.icon(
                          onPressed:
                              isDownloading
                                  ? null
                                  : () async {
                                    setStateDialog(() => isDownloading = true);
                                    try {
                                      // Guardamos en galería
                                      final result =
                                          await ImageGallerySaver.saveImage(
                                            currentImageBytes,
                                            quality: 100,
                                            name:
                                                "Mascota_${DateTime.now().millisecondsSinceEpoch}",
                                          );

                                      // Verificamos si fue exitoso
                                      if (result != null &&
                                          result['isSuccess'] == true) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              '¡Guardado en la galería! 📸',
                                            ),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                      } else {
                                        throw Exception("Error al guardar");
                                      }
                                    } catch (e) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'No se pudo guardar la imagen.',
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    } finally {
                                      setStateDialog(
                                        () => isDownloading = false,
                                      );
                                    }
                                  },
                          icon:
                              isDownloading
                                  ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.green,
                                    ),
                                  )
                                  : const Icon(
                                    Icons.download_rounded,
                                    color: Colors.green,
                                  ),
                          label: Text(
                            isDownloading ? 'Guardando...' : 'Descargar',
                            style: const TextStyle(
                              color: Colors.green,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        // BOTÓN CERRAR
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                            '¡Me encanta!',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildOpcionFoto({
    required IconData icono,
    required String texto,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: color.withAlpha(20),
            child: Icon(icono, size: 32, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            texto,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }
}
