import 'dart:convert'; // 🔥 NUEVO: Para procesar el mensaje de Python
import 'dart:typed_data'; // 🔥 NUEVO: Para manejar los bytes de la imagen Base64
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:image_picker/image_picker.dart';
import 'package:web_socket_channel/web_socket_channel.dart'; // El cable WebSocket
import 'package:http/http.dart'
    as http; // 🔥 NUEVO: El cartero que habla con Python

class ServiceDetailPage extends StatefulWidget {
  final Map<String, dynamic> service;

  const ServiceDetailPage({super.key, required this.service});

  @override
  State<ServiceDetailPage> createState() => _ServiceDetailPageState();
}

class _ServiceDetailPageState extends State<ServiceDetailPage> {
//
//mapa de imagenes
final Map<String, List<Map<String, dynamic>>> ropaPorProducto = {

  /// CAMISAS
  'Camisa': [

    {
      'color': Colors.grey,
      'imagen': 'assets/images/camisa_gris_oscuro.webp',
    },

    {
      'color': Colors.grey,
      'imagen': 'assets/images/camisa_gris.webp',
    },

    {
      'color': Colors.red,
      'imagen': 'assets/images/camisa_guinda.webp',
    },
  ],

  /// BUZOS
  'Buzo': [

    {
      'color': Colors.blue,
      'imagen': 'assets/images/buzo_azul.webp',
    },

    {
      'color': Colors.black,
      'imagen': 'assets/images/buzo_gris_oscuro.webp',
    },

    {
      'color': Colors.green,
      'imagen': 'assets/images/buzo_verde_militar.webp',
    },
  ],

  /// IMPERMEABLES
  'Impermeable': [

    {
      'color': Colors.yellow,
      'imagen': 'assets/images/impermeable_amarillo.jpg',
    },

    {
      'color': Colors.red,
      'imagen': 'assets/images/impermeable_rojo.jpg',
    },

    {
      'color': Colors.green,
      'imagen': 'assets/images/impermeable_verde.jpg',
    },
  ],

  /// COLLARES
  'Collar': [

    {
      'color': Colors.blue,
      'imagen': 'assets/images/collar_azul.webp',
    },

    {
      'color': Colors.pink,
      'imagen': 'assets/images/collar_fucsia.webp',
    },

    {
      'color': Colors.yellow,
      'imagen': 'assets/images/collar_amarillo.webp',
    },
  ],

  /// CORBATAS
  'Corbata': [

    {
      'color': Colors.black,
      'imagen': 'assets/images/corbata_negra.jpg',
    },

    {
      'color': Colors.red,
      'imagen': 'assets/images/corbata_roja.jpg',
    },
  ],

  /// PELOTAS
  'Pelota': [

    {
      'color': Colors.blue,
      'imagen': 'assets/images/pelota_azul.webp',
    },

    {
      'color': Colors.pink,
      'imagen': 'assets/images/pelota_rosa.webp',
    },
  ],
};
//
//Para detectar los objetos 
String _detectarTipoProducto(String nombre) {

  final texto = nombre.toLowerCase();

  if (texto.contains('camisa')) {
    return 'Camisa';
  }

  if (texto.contains('buzo')) {
    return 'Buzo';
  }

  if (texto.contains('impermeable')) {
    return 'Impermeable';
  }

  if (texto.contains('collar')) {
    return 'Collar';
  }

  if (texto.contains('corbata')) {
    return 'Corbata';
  }

  if (texto.contains('pelota')) {
    return 'Pelota';
  }

  return 'Camisa';
}


//
// Para selecionar por color de ropa
    List<Color> _obtenerColoresProducto(String nombre) {

    if (nombre.toLowerCase().contains('polera')) {
      return [
        Colors.red,
        Colors.blue,
        Colors.black,
        Colors.orange,
        Colors.pink,
      ];
    }

    if (nombre.toLowerCase().contains('abrigo')) {
      return [
        Colors.blue,
        Colors.red,
        Colors.green,
        Colors.purple,
      ];
    }

    if (nombre.toLowerCase().contains('vestido')) {
      return [
        Colors.pink,
        Colors.purple,
        Colors.red,
        Colors.black,
      ];
    }

    return [
      Colors.teal,
      Colors.orange,
      Colors.black,
    ];
  }

  List<String> _obtenerTallasProducto(String nombre) {

    if (nombre.toLowerCase().contains('abrigo')) {
      return ['S', 'M', 'L'];
    }

    return ['XS', 'S', 'M', 'L', 'XL'];
  }

  String _obtenerTagProducto(String nombre) {

    if (nombre.toLowerCase().contains('abrigo')) {
      return 'POPULAR';
    }

    if (nombre.toLowerCase().contains('vestido')) {
      return 'NEW';
    }

    return 'TREND';
  }


//
//

  // --- VARIABLES PARA EL SISTEMA DE RESEÑAS ---
  int _currentRating = 0;
  final TextEditingController _commentController = TextEditingController();
  late double _displayRating;

  // --- NUEVAS VARIABLES: CARRITO Y CATEGORÍAS ---
  String _categoriaSeleccionada = 'Todo';
  final List<String> _categorias = ['Todo', 'Ropa', 'Accesorios', 'Juguetes'];

  int _cantidadCarrito = 0;
  double _totalCarrito = 0.0;

  // Inicializamos el ImagePicker para usar la cámara en la ropa
  final ImagePicker _picker = ImagePicker();

  // 🔥 NUEVAS VARIABLES WEBSOCKET (TIEMPO REAL)
  late WebSocketChannel _channel;
  List<Map<String, dynamic>> _productosLocal = [];

  @override
  void initState() {
    super.initState();
    _displayRating = (widget.service['rating'] as num).toDouble();

    // 1. Cargamos los productos iniciales estáticos a nuestra lista dinámica
    _productosLocal = List<Map<String, dynamic>>.from(
      widget.service['productos'] ?? [],
    );

    // 2. 🔌 CONECTAMOS AL WEBSOCKET DE PYTHON
    // Usando tu IP local para pruebas inalámbricas
    _channel = WebSocketChannel.connect(
      Uri.parse('ws://192.168.0.8:8000/ws/productos'),
    );

    // 3. 🎧 ESCUCHAMOS NUEVOS PRODUCTOS EN TIEMPO REAL
    _channel.stream.listen((mensaje) {
      final nuevoProducto = jsonDecode(mensaje);

      // Solo actualizamos si seguimos en la pantalla
      if (mounted) {
        setState(() {
          // Añadimos el nuevo producto al INICIO de la lista (índice 0)
          _productosLocal.insert(0, {
            'nombre': nuevoProducto['nombre'],
            'precio': nuevoProducto['precio'],
            'categoria': nuevoProducto['categoria'],
            // Asignamos un ícono genérico basado en la categoría o uno por defecto
            'imagen': Icons.checkroom_rounded,
          });
        });

        // Mostramos el aviso de que llegó algo nuevo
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

  // --- FUNCIÓN: AÑADIR AL CARRITO ---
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

  // Función para enviar la reseña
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
        content: Text('¡Gracias por calificar este servicio! 🐾'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    _channel.sink.close(); // 🔥 IMPORTANTE: Desconectar el WebSocket al salir
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color mainColor = widget.service['color'] ?? const Color(0xFF1976D2);
    final IconData mainIcon = widget.service['icono'] ?? Icons.pets_rounded;

    // 🔥 LÓGICA DE FILTRADO ACTUALIZADA AL TIEMPO REAL
    // Ahora leemos de `_productosLocal` en lugar de la variable estática
    final List<Map<String, dynamic>> productosFiltrados =
        _categoriaSeleccionada == 'Todo'
            ? _productosLocal
            : _productosLocal
                .where((p) => p['categoria'] == _categoriaSeleccionada)
                .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: const Text(
          'Detalles del Servicio',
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
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. CABECERA PREMIUM ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(10),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: mainColor.withAlpha(30),
                    child: Icon(mainIcon, size: 40, color: mainColor),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.service['name'],
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.withAlpha(30),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Colors.orange,
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$_displayRating',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (widget.service['tipo'] != null)
                        Chip(
                          label: Text(widget.service['tipo']),
                          backgroundColor: mainColor.withAlpha(20),
                          labelStyle: TextStyle(
                            color: mainColor,
                            fontWeight: FontWeight.bold,
                          ),
                          side: BorderSide.none,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: Colors.grey,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.service['location'] ?? 'Ubicación no disponible',
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // --- 1.5. CATÁLOGO DE PRODUCTOS (CON CATEGORÍAS) ---
            if (_productosLocal.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ropa y Accesorios',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // MENU DE CATEGORÍAS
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
                            onTap: () {
                              setState(() {
                                _categoriaSeleccionada = categoria;
                              });
                            },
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

                    // CUADRÍCULA DE PRODUCTOS
                    productosFiltrados.isEmpty
                        ? const Padding(
                          padding: EdgeInsets.all(20.0),
                          child: Center(
                            child: Text(
                              'No hay productos en esta categoría 🐶',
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
                                childAspectRatio: 0.70,
                              ),
                          itemCount: productosFiltrados.length,
                          itemBuilder: (context, index) {
                            return _buildProductoCard(
                              productosFiltrados[index],
                              context,
                            );
                          },
                        ),
                  ],
                ),
              ),

            // --- 2. DEJA TU OPINIÓN ---
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.blue.withAlpha(50),
                    width: 2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '¿Qué te pareció este lugar?',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _currentRating = index + 1;
                            });
                          },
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
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Escribe un comentario (Opcional)...',
                        hintStyle: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 14,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.all(16),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _enviarResena,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1976D2),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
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

            // --- 3. OPINIONES EXISTENTES ---
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Reseñas de Clientes',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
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
                              const Icon(
                                Icons.format_quote_rounded,
                                color: Colors.grey,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  opinion,
                                  style: TextStyle(
                                    color: Colors.grey[800],
                                    fontSize: 15,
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
          ],
        ),
      ),

      // --- 4. BOTONERA INFERIOR (CARRITO + MAPA) ---
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_cantidadCarrito > 0)
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Abriendo pasarela de pago... 💳'),
                  ),
                );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(30),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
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
            ),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(color: Colors.transparent),
            child: ElevatedButton.icon(
              onPressed: () => _showMap(context, mainColor),
              icon: const Icon(Icons.map_rounded),
              label: const Text(
                'Ver Ubicación en Mapa',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1976D2),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET DE TARJETA DE PRODUCTO CON DOS BOTONES ---
Widget _buildProductoCard(
  Map<String, dynamic> producto,
  BuildContext context,
) {

  ValueNotifier<int> colorSeleccionado = ValueNotifier(0);
  ValueNotifier<int> tallaSeleccionada = ValueNotifier(2);

  final tipo =
      _detectarTipoProducto(producto['nombre']);

  final variantes =
      ropaPorProducto[tipo]!;

  final colores = variantes
      .map<Color>((e) => e['color'] as Color)
      .toList();

  final tallas =
      _obtenerTallasProducto(producto['nombre']);

  final tag =
      _obtenerTagProducto(producto['nombre']);

  return Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),

      gradient: LinearGradient(
        colors: [
          Colors.white,
          colores[0].withAlpha(15),
        ],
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

                /// TAG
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

                /// PRODUCTO
                Expanded(
                  child: Center(
                    child: ValueListenableBuilder(
                      valueListenable: colorSeleccionado,

                      builder: (context, value, child) {
                              final tipo =
                                  _detectarTipoProducto(producto['nombre']);

                              final variantes =
                                  ropaPorProducto[tipo]!;

                              final imagenActual =
                                  variantes[value]['imagen'];
                            return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),

                          width: 110,
                          height: 110,

                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colores[value].withAlpha(30),
                          ),


//
      child: Padding(
        padding: const EdgeInsets.all(12),

        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),

        child: Image.asset(
          imagenActual,
          width: 350,
          height: 350,
          fit: BoxFit.contain,
        ),
        ),
      ),
//

                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                /// NOMBRE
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

                /// PRECIO
                Text(
                  'Bs ${producto['precio']}',

                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),

                const SizedBox(height: 12),

                /// COLORES
                Row(
                  children: List.generate(colores.length, (index) {

                    return ValueListenableBuilder(
                      valueListenable: colorSeleccionado,

                      builder: (context, value, child) {

                        final selected = value == index;

                        return GestureDetector(
                          onTap: () {
                            colorSeleccionado.value = index;
                          },

                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),

                            margin: const EdgeInsets.only(right: 8),

                            width: selected ? 26 : 20,
                            height: selected ? 26 : 20,

                            decoration: BoxDecoration(
                              color: colores[index],
                              shape: BoxShape.circle,

                              border: Border.all(
                                color: selected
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

                const SizedBox(height: 14),

                /// TALLAS
                Row(
                  children: List.generate(tallas.length, (index) {

                    return ValueListenableBuilder(
                      valueListenable: tallaSeleccionada,

                      builder: (context, value, child) {

                        final selected = value == index;

                        return GestureDetector(
                          onTap: () {
                            tallaSeleccionada.value = index;
                          },

                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),

                            margin: const EdgeInsets.only(right: 6),

                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),

                            decoration: BoxDecoration(
                              color: selected
                                  ? Colors.deepPurple
                                  : Colors.grey.shade200,

                              borderRadius: BorderRadius.circular(10),
                            ),

                            child: Text(
                              tallas[index],

                              style: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : Colors.black,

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

                const SizedBox(height: 16),

                /// BOTONES
                Row(
                  children: [

                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                        ),

                        onPressed: () =>
                            _abrirProbadorVirtual(context, producto),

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

                        onPressed: () =>
                            _agregarAlCarrito(
                              producto['precio'].toDouble(),
                            ),

                        icon: const Icon(Icons.shopping_bag_outlined),

                        label: const Text(
                          'Agregar',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

//
//
//


  // --- MAPA EMERGENTE ---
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

  // --- 6. LÓGICA DE LA CÁMARA Y CONEXIÓN IA (BOTTOM SHEET) ---
  void _abrirProbadorVirtual(
    BuildContext context,
    Map<String, dynamic> producto,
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
                    'Probador con IA',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[900],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Sube una foto frontal de tu mascota para ver cómo le queda: ${producto['nombre']}',
                style: TextStyle(color: Colors.grey[600], fontSize: 16),
              ),
              const SizedBox(height: 32),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildOpcionFoto(
                    icono: Icons.camera_alt_rounded,
                    texto: 'Cámara',
                    color: Colors.orange,
                    onTap: () async {
                      Navigator.pop(context); // Cierra el menú inferior
                      try {
                        final XFile? photo = await _picker.pickImage(
                          source: ImageSource.camera,
                          imageQuality: 80, // Calidad optimizada para red
                        );
                        if (photo != null) {
                          _enviarAInteligenciaArtificial(photo, producto);
                        }
                      } catch (e) {
                        debugPrint("Error abriendo cámara: $e");
                      }
                    },
                  ),
                  _buildOpcionFoto(
                    icono: Icons.photo_library_rounded,
                    texto: 'Galería',
                    color: const Color(0xFF1976D2),
                    onTap: () async {
                      Navigator.pop(context); // Cierra el menú inferior
                      try {
                        final XFile? image = await _picker.pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 80,
                        );
                        if (image != null) {
                          _enviarAInteligenciaArtificial(image, producto);
                        }
                      } catch (e) {
                        debugPrint("Error abriendo galería: $e");
                      }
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

  // --- 🚀 LA CONEXIÓN FRONTEND -> BACKEND ---
  Future<void> _enviarAInteligenciaArtificial(
    XFile imagenFile,
    Map<String, dynamic> producto,
  ) async {
    // 1. Mostrar pantalla de carga interactiva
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
                "La IA está trabajando en la foto... 🪄\nPor favor espera.",
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );

    try {
      // ⚠️ ATENCIÓN: Usamos la misma IP que el WebSocket
      var uri = Uri.parse('http://192.168.0.8:8000/api/v1/editar-mascota');

      // Creamos la petición de tipo "Formulario" (Multipart) para enviar archivos
      var request = http.MultipartRequest('POST', uri);

      // 2. Adjuntamos la instrucción (Prompt) dinámicamente con el nombre de la ropa
      request.fields['prompt'] =
          'A realistic, high-quality photo of this pet wearing a ${producto['nombre']}';

      // 3. Adjuntamos la foto real que el usuario seleccionó
      request.files.add(
        await http.MultipartFile.fromPath('imagen', imagenFile.path),
      );

      // 4. Enviamos al servidor Python y esperamos la respuesta (los 4 segundos simulados)
      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      // Quitamos el cartel circular de carga
      if (mounted) Navigator.pop(context);

      if (response.statusCode == 200) {
        // 5. Extraemos el código Base64 que nos mandó Python
        var jsonResponse = jsonDecode(responseData);
        String base64String = jsonResponse['image_base64'];

        // Decodificamos el texto Base64 a bytes de imagen para que Flutter pueda pintarlo
        Uint8List imageBytes = base64Decode(base64String);

        // 6. Mostramos el resultado espectacular en pantalla
        if (mounted) _mostrarResultadoIA(imageBytes, producto['nombre']);
      } else {
        throw Exception(
          "El servidor devolvió un error: ${response.statusCode}",
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context); // Quita la carga si falla
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error de conexión: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // --- 🖼️ PANTALLA PARA MOSTRAR LA FOTO RESULTANTE ---
  void _mostrarResultadoIA(Uint8List imagenBytes, String nombreProducto) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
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
              // Pintamos la imagen usando memoria, sin tener que guardarla como archivo
              Image.memory(imagenBytes, fit: BoxFit.contain),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Así se vería con: $nombreProducto',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  '¡Me encanta!',
                  style: TextStyle(fontSize: 18, color: Colors.blue),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Widget auxiliar para los botones del Bottom Sheet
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
            backgroundColor: color.withAlpha(30),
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
