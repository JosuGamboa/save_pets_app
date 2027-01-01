import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart'; // 🔥 NUEVA LIBRERÍA PARA LA GRÁFICA
import 'service_detail_page.dart'; // Importante para la redirección

class NutritionPage extends StatefulWidget {
  const NutritionPage({super.key});

  @override
  State<NutritionPage> createState() => _NutritionPageState();
}

class _NutritionPageState extends State<NutritionPage> {
  final TextEditingController _pesoController = TextEditingController();
  bool _isLoading = false;
  String _resultadoGramos = "";
  String _mensajeIA = ""; // 🔥 VARIABLE PARA EL MENSAJE DE PYTHON

  // 🔥 VARIABLES PARA LOS SELECTORES DE LA IA
  String _especieSeleccionada = 'Perro';
  String _actividadSeleccionada = 'Normal';
  final List<String> _nivelesActividad = [
    'Baja (Sedentario)',
    'Normal',
    'Alta (Muy activo)',
  ];

  // 📝 Base de datos simulada de Recomendaciones vinculadas a Servicios Reales
  final List<Map<String, dynamic>> _recomendaciones = [
    {
      'nombre': 'Royal Canin Adulto 15kg',
      'categoria': 'Alimento Seco',
      'imagen': 'assets/images/perrocomida.jpg',
      'precio': 450.00,
      'servicioVinculado': {
        'name': 'Clínica Veterinaria Unifranz',
        'color': const Color(0xFF1976D2),
        'icono': Icons.local_hospital_rounded,
        'rating': 4.8,
        'location': 'Av. Villarroel, Cochabamba',
        'opinions': ['Excelente atención', 'Muy limpio'],
        'productos': [
          {
            'nombre': 'Royal Canin Adulto 15kg',
            'precio': 450.0,
            'categoria': 'Comida',
            'imagen': Icons.shopping_bag,
          },
          {
            'nombre': 'Correa de Cuero',
            'precio': 85.0,
            'categoria': 'Accesorios',
            'imagen': Icons.pets,
          },
        ],
      },
    },
    {
      'nombre': 'Whiskas Alimento Húmedo (Caja 12u)',
      'categoria': 'Alimento Húmedo',
      'imagen': 'assets/images/gatocomida.jpg',
      'precio': 85.00,
      'servicioVinculado': {
        'name': 'PetShop Huellitas',
        'color': const Color(0xFFE65100),
        'icono': Icons.storefront_rounded,
        'rating': 4.5,
        'location': 'Zona Norte, Cochabamba',
        'opinions': ['Tienen mucha variedad'],
        'productos': [
          {
            'nombre': 'Whiskas Alimento Húmedo (Caja 12u)',
            'precio': 85.0,
            'categoria': 'Comida',
            'imagen': Icons.shopping_basket,
          },
          {
            'nombre': 'Rascador para Gatos',
            'precio': 120.0,
            'categoria': 'Accesorios',
            'imagen': Icons.toys,
          },
        ],
      },
    },
  ];

  // 🔥 FUNCIÓN QUE LLAMA A TU IA DE REGRESIÓN LINEAL EN PYTHON
  Future<void> _calcularRacion() async {
    if (_pesoController.text.isEmpty) return;

    setState(() {
      _isLoading = true;
      _resultadoGramos = "";
      _mensajeIA = "";
    });

    try {
      // Usamos 127.0.0.1 para Edge/Chrome. (Cambiar a 192.168.0.8 para celular físico)
      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/api/v1/calcular-racion'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "peso_kg": double.parse(_pesoController.text),
          "especie": _especieSeleccionada,
          "actividad": _actividadSeleccionada,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _resultadoGramos = data['gramos_diarios_recomendados'].toString();
          _mensajeIA = data['mensaje'].toString(); // 🔥 GUARDAMOS EL MENSAJE
          _isLoading = false;
        });
      } else {
        throw Exception('Error del servidor');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error el peso max es de 100 kg: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // 🔥 NUEVA FUNCIÓN: OBTIENE LOS DATOS Y MUESTRA LA GRÁFICA DEL MODELO IA
  // 🔥 FUNCIÓN ACTUALIZADA: PIDE LA EVOLUCIÓN DE LA MASCOTA
  Future<void> _mostrarGraficaModelo() async {
    if (_pesoController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Primero ingresa el peso de tu mascota para ver su evolución',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final double pesoActual = double.parse(_pesoController.text);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => const Center(
            child: CircularProgressIndicator(color: Colors.teal),
          ),
    );

    try {
      // Llamamos al nuevo endpoint enviando el peso actual
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/api/v1/evolucion-mascota/$pesoActual'),
      );

      if (!mounted) return;
      Navigator.pop(context); // Cerramos carga

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final List<dynamic> historialRaw = data['historial_mascota'];
        final List<dynamic> curvaRaw = data['curva_ideal'];
        final String mensaje = data['mensaje_didactico'];

        List<FlSpot> puntosHistorial =
            historialRaw
                .map(
                  (e) => FlSpot(e['peso'].toDouble(), e['gramos'].toDouble()),
                )
                .toList();
        List<FlSpot> puntosCurva =
            curvaRaw
                .map(
                  (e) => FlSpot(e['peso'].toDouble(), e['gramos'].toDouble()),
                )
                .toList();

        _construirModalGrafica(
          puntosHistorial,
          puntosCurva,
          mensaje,
          pesoActual,
        );
      } else {
        throw Exception('Error al obtener datos');
      }
    } catch (e) {
      if (Navigator.canPop(context)) Navigator.pop(context);
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
    }
  }

  // 🔥 WIDGET ACTUALIZADO: DISEÑO DIDÁCTICO PARA EL USUARIO FINAL
  void _construirModalGrafica(
    List<FlSpot> puntosHistorial,
    List<FlSpot> puntosCurva,
    String mensaje,
    double pesoActual,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            height: MediaQuery.of(context).size.height * 0.75,
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Row(
                  children: [
                    Icon(Icons.timeline_rounded, color: Colors.teal, size: 28),
                    SizedBox(width: 10),
                    Text(
                      "Evolución de tu Mascota",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // 🔥 Mensaje amigable en lugar de la fórmula
                Text(
                  mensaje,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 30),

                Expanded(
                  child: LineChart(
                    LineChartData(
                      lineTouchData: const LineTouchData(
                        enabled: false,
                      ), // Quitamos el cuadro gris
                      extraLinesData: ExtraLinesData(
                        verticalLines: [
                          VerticalLine(
                            x: pesoActual,
                            color: Colors.redAccent,
                            strokeWidth: 2,
                            dashArray: [5, 5],
                            label: VerticalLineLabel(
                              show: true,
                              alignment: Alignment.topRight,
                              padding: const EdgeInsets.only(bottom: 10),
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold,
                              ),
                              labelResolver:
                                  (line) => 'Peso Actual\n(${line.x} kg)',
                            ),
                          ),
                        ],
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: true,
                        horizontalInterval: 50,
                        verticalInterval: 5,
                        getDrawingHorizontalLine:
                            (value) => FlLine(
                              color: Colors.grey.shade100,
                              strokeWidth: 1,
                            ),
                        getDrawingVerticalLine:
                            (value) => FlLine(
                              color: Colors.grey.shade100,
                              strokeWidth: 1,
                            ),
                      ),
                      titlesData: FlTitlesData(
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          axisNameWidget: const Text(
                            "Crecimiento (KG)",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: 5,
                          ),
                        ),
                        leftTitles: AxisTitles(
                          axisNameWidget: const Text(
                            "Dieta (Gramos)",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          axisNameSize: 20,
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 45,
                            interval: 50,
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      minX: 0,
                      maxX:
                          pesoActual +
                          10, // La gráfica termina un poco después de su peso actual
                      minY: 0,
                      maxY: puntosCurva.last.y + 50,
                      lineBarsData: [
                        // 1. Curva Ideal (Proyección a futuro)
                        LineChartBarData(
                          spots: puntosCurva,
                          isCurved: true,
                          color: Colors.teal.withAlpha(150), // Línea más suave
                          barWidth: 4,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            color: Colors.teal.withAlpha(30),
                          ), // Relleno abajo de la curva
                        ),
                        // 2. El Historial Real de su mascota
                        LineChartBarData(
                          spots: puntosHistorial,
                          isCurved: false,
                          color: Colors.orange,
                          barWidth: 2,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter:
                                (spot, percent, barData, index) =>
                                    FlDotCirclePainter(
                                      radius: 6,
                                      color: Colors.orange,
                                      strokeWidth: 3,
                                      strokeColor: Colors.white,
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: Colors.orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      "Historial de tu mascota",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Container(
                      width: 20,
                      height: 4,
                      color: Colors.teal.withAlpha(150),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      "Proyección Ideal IA",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
    );
  }

  // 🔥 NUEVA FUNCIÓN: MUESTRA EL PANEL INFERIOR CON LA INFORMACIÓN EDUCATIVA
  void _mostrarDetalleGuia(String tipo) {
    String titulo = "";
    String contenido = "";
    IconData icono = Icons.info;
    Color color = Colors.blue;

    if (tipo == 'toxicos') {
      titulo = "Alimentos Prohibidos 🚫";
      icono = Icons.warning_rounded;
      color = Colors.redAccent;
      contenido =
          "• Chocolate: Contiene teobromina, tóxica para el corazón.\n"
          "• Uvas y Pasas: Causan insuficiencia renal rápida.\n"
          "• Cebolla/Ajo: Destruyen los glóbulos rojos.\n"
          "• Edulcorantes (Xilitol): Provocan fallos hepáticos graves.";
    } else if (tipo == 'hidratacion') {
      titulo = "Hidratación Óptima 💧";
      icono = Icons.water_drop_rounded;
      color = Colors.blue;
      contenido =
          "Como regla general, un perro saludable debe beber entre 50ml y 60ml de agua por cada kilo de peso al día.\n\n"
          "Si tu mascota come alimento seco, su necesidad de agua fresca aumenta considerablemente.";
    } else if (tipo == 'peso') {
      titulo = "Control de Peso ⚖️";
      icono = Icons.monitor_weight_rounded;
      color = Colors.purple;
      contenido =
          "Para saber si tiene su peso ideal:\n\n"
          "1. Las costillas deben sentirse al tacto pero no verse.\n"
          "2. Desde arriba, debe notarse una 'cintura' marcada.\n"
          "3. El abdomen debe estar ligeramente retraído hacia arriba.";
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),
                Icon(icono, color: color, size: 48),
                const SizedBox(height: 12),
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  contenido,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey[700],
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Entendido",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        shadowColor: Colors.black12,
        title: const Text(
          'Herramientas Nutricionales',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. HERO: LA CALCULADORA PREDICTIVA IA ---
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF00695C),
                    Color(0xFF26A69A),
                  ], // Tonos Teal/Verdes para nutrición
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00695C).withAlpha(80),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.insights_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'IA Predictiva',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Calculadora de\nRación Diaria',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 🔥 SELECTOR DE PERRO / GATO
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap:
                              () => setState(
                                () => _especieSeleccionada = 'Perro',
                              ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color:
                                  _especieSeleccionada == 'Perro'
                                      ? Colors.white
                                      : Colors.white.withAlpha(30),
                              borderRadius: const BorderRadius.horizontal(
                                left: Radius.circular(12),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.pets,
                                  color:
                                      _especieSeleccionada == 'Perro'
                                          ? const Color(0xFF00695C)
                                          : Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Perro',
                                  style: TextStyle(
                                    color:
                                        _especieSeleccionada == 'Perro'
                                            ? const Color(0xFF00695C)
                                            : Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: GestureDetector(
                          onTap:
                              () =>
                                  setState(() => _especieSeleccionada = 'Gato'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color:
                                  _especieSeleccionada == 'Gato'
                                      ? Colors.white
                                      : Colors.white.withAlpha(30),
                              borderRadius: const BorderRadius.horizontal(
                                right: Radius.circular(12),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.catching_pokemon,
                                  color:
                                      _especieSeleccionada == 'Gato'
                                          ? const Color(0xFF00695C)
                                          : Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Gato',
                                  style: TextStyle(
                                    color:
                                        _especieSeleccionada == 'Gato'
                                            ? const Color(0xFF00695C)
                                            : Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 🔥 SELECTOR DE ACTIVIDAD
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _actividadSeleccionada,
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Color(0xFF00695C),
                        ),
                        items:
                            _nivelesActividad.map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(
                                  value,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              );
                            }).toList(),
                        onChanged:
                            (newValue) => setState(
                              () => _actividadSeleccionada = newValue!,
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Input de Peso
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TextField(
                      controller: _pesoController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Peso en KG (Ej. 12.5)',
                        hintStyle: TextStyle(
                          color: Colors.grey.shade400,
                          fontWeight: FontWeight.normal,
                          fontSize: 16,
                        ),
                        prefixIcon: const Icon(
                          Icons.scale_rounded,
                          color: Color(0xFF00695C),
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Botón Calcular / Cargando / Resultado
                  if (_isLoading)
                    const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  else if (_resultadoGramos.isNotEmpty)
                    // 🔥 NUEVA TARJETA PREMIUM DE RESULTADOS
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.orange.shade400,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.pets_rounded,
                            color: Colors.orange,
                            size: 36,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Porción Ideal Calculada',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$_resultadoGramos g',
                            style: TextStyle(
                              color: Colors.orange.shade600,
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.teal.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _mensajeIA,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.teal.shade800,
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _resultadoGramos = "";
                                _mensajeIA = "";
                                _pesoController.clear();
                              });
                            },
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Calcular otro peso'),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.orange.shade600,
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange.shade400,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        onPressed: _calcularRacion,
                        child: const Text(
                          'Calcular Ahora',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  // 🔥 BOTÓN PARA VER LA GRÁFICA DEL MODELO
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: _mostrarGraficaModelo,
                      icon: const Icon(
                        Icons.auto_graph_rounded,
                        color: Colors.white70,
                      ),
                      label: const Text(
                        'Ver Modelo Matemático (IA)',
                        style: TextStyle(
                          color: Colors.white,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // --- 2. GUÍAS RÁPIDAS (Carrusel) ---
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                'Guías Rápidas',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 140,
              child: ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  // 🔥 AHORA SÍ PASAMOS LOS PARÁMETROS DE FORMA NOMBRADA
                  _buildGuiaCard(
                    titulo: 'Alimentos\nTóxicos',
                    subtitulo: 'Lo que nunca deben comer',
                    icono: Icons.warning_rounded,
                    color: Colors.redAccent,
                    onTap: () => _mostrarDetalleGuia('toxicos'),
                  ),
                  _buildGuiaCard(
                    titulo: 'Hidratación\nÓptima',
                    subtitulo: 'Calcula cuánta agua necesitan',
                    icono: Icons.water_drop_rounded,
                    color: Colors.blue,
                    onTap: () => _mostrarDetalleGuia('hidratacion'),
                  ),
                  _buildGuiaCard(
                    titulo: 'Control\nde Peso',
                    subtitulo: 'Detecta si tiene sobrepeso',
                    icono: Icons.monitor_weight_rounded,
                    color: Colors.purple,
                    onTap: () => _mostrarDetalleGuia('peso'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // --- 3. SECCIÓN DE RECOMENDACIONES ---
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                'Recomendados para ti',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Lista de productos
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _recomendaciones.length,
              itemBuilder: (context, index) {
                final rec = _recomendaciones[index];
                return GestureDetector(
                  onTap: () {
                    // 🔥 REDIRECCIÓN MÁGICA: Mandamos al usuario a la vista de detalles
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => ServiceDetailPage(
                              service: rec['servicioVinculado'],
                            ),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(5),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Imagen del producto
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: const BorderRadius.horizontal(
                              left: Radius.circular(20),
                            ),
                          ),
                          child: Image.asset(
                            rec['imagen'],
                            fit: BoxFit.cover,
                            errorBuilder:
                                (c, e, s) => const Icon(
                                  Icons.shopping_basket,
                                  color: Colors.grey,
                                  size: 40,
                                ),
                          ),
                        ),
                        // Detalles del producto
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withAlpha(20),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    rec['categoria'],
                                    style: const TextStyle(
                                      color: Colors.blue,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  rec['nombre'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Color(0xFF1E293B),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Bs ${rec['precio']}',
                                      style: const TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      color: Colors.grey,
                                      size: 16,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.storefront_rounded,
                                      size: 12,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        'Vendido por: ${rec['servicioVinculado']['name']}',
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 11,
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
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // --- WIDGET PARA LAS TARJETAS DE GUÍAS RÁPIDAS (CON CLIC) ---
  Widget _buildGuiaCard({
    required String titulo,
    required String subtitulo,
    required IconData icono,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 16),
      child: Material(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          splashColor: color.withAlpha(40),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icono, color: color, size: 32),
                const Spacer(),
                Text(
                  titulo,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.grey.shade800,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitulo,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
