import 'dart:convert';
import 'package:flutter/material.dart';

// ============================================================================
// 1. MODELO DTO (Preparado para recibir datos desde FastAPI / Panel Web React)
// ============================================================================
class MascotaAdopcion {
  final int id;
  final String codigo;
  final String nombre;
  final String especie; // 'Perro' | 'Gato'
  final String raza;
  final String edad;
  final String sexo; // 'Macho' | 'Hembra'
  final String tamano; // 'Pequeño' | 'Mediano' | 'Grande'
  final double pesoKg;
  final String
  estadoAdopcion; // 'Disponible' | 'Adopción Urgente' | 'En Proceso'
  final String sede;
  final String imagen; // Soporta ruta 'assets/...', URL 'http...' o Base64
  final bool vacunado;
  final bool esterilizado;
  final bool desparasitado;
  final int nivelEnergia; // 1 a 5
  final List<String> compatibilidad; // Ej: ['Niños', 'Depto', 'Otros perros']
  final String historiaClinica;
  int interesados;
  bool isLiked;
  bool isSaved;

  MascotaAdopcion({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.especie,
    required this.raza,
    required this.edad,
    required this.sexo,
    required this.tamano,
    required this.pesoKg,
    required this.estadoAdopcion,
    required this.sede,
    required this.imagen,
    required this.vacunado,
    required this.esterilizado,
    required this.desparasitado,
    required this.nivelEnergia,
    required this.compatibilidad,
    required this.historiaClinica,
    this.interesados = 0,
    this.isLiked = false,
    this.isSaved = false,
  });

  // Constructor para mapear el JSON que enviará el Backend (FastAPI / WebSockets)
  factory MascotaAdopcion.fromJson(Map<String, dynamic> json) {
    return MascotaAdopcion(
      id: json['id'] ?? 0,
      codigo: json['codigo'] ?? 'UF-000',
      nombre: json['nombre'] ?? 'Sin nombre',
      especie: json['especie'] ?? 'Perro',
      raza: json['raza'] ?? 'Mestizo',
      edad: json['edad'] ?? 'Desconocida',
      sexo: json['sexo'] ?? 'Macho',
      tamano: json['tamano'] ?? 'Mediano',
      pesoKg: (json['peso_kg'] ?? 5.0).toDouble(),
      estadoAdopcion: json['estado_adopcion'] ?? 'Disponible',
      sede: json['sede'] ?? 'Fundación Unifranz Cbba',
      imagen: json['imagen'] ?? 'assets/images/LOGO-FUNDACION-UNIFRANZ.png',
      vacunado: json['vacunado'] ?? true,
      esterilizado: json['esterilizado'] ?? false,
      desparasitado: json['desparasitado'] ?? true,
      nivelEnergia: json['nivel_energia'] ?? 3,
      compatibilidad: List<String>.from(json['compatibilidad'] ?? ['Familias']),
      historiaClinica: json['historia_clinica'] ?? '',
      interesados: json['interesados'] ?? 1,
    );
  }
}

// ============================================================================
// 2. VISTA PRINCIPAL DEL PORTAL DE ADOPCIÓN
// ============================================================================
class CarePage extends StatefulWidget {
  const CarePage({super.key});

  @override
  State<CarePage> createState() => _CarePageState();
}

class _CarePageState extends State<CarePage> {
  String selectedAnimal = 'Todos';
  String selectedBreed = 'Todas';
  String searchQuery = '';
  bool showOnlySaved = false;
  bool isGridView = false; // Alternar entre Lista Compacta y Cuadrícula

  final TextEditingController _searchController = TextEditingController();

  final Map<String, List<String>> breeds = {
    'Perro': ['Todas', 'Mestizo', 'Labrador', 'Pug', 'Pastor Alemán'],
    'Gato': ['Todas', 'Mestizo', 'Persa', 'Siamés', 'Maine Coon'],
  };

  late List<MascotaAdopcion> _mascotas;

  @override
  void initState() {
    super.initState();
    _cargarMascotasIniciales();
  }

  void _cargarMascotasIniciales() {
    _mascotas = [
      MascotaAdopcion(
        id: 1,
        codigo: 'UF-CBBA-014',
        nombre: 'Max',
        especie: 'Perro',
        raza: 'Labrador',
        edad: '2 años',
        sexo: 'Macho',
        tamano: 'Grande',
        pesoKg: 24.5,
        estadoAdopcion: 'Disponible',
        sede: 'Clínica Unifranz • Cercado',
        imagen: 'assets/images/cepilladoperro.jpg',
        vacunado: true,
        esterilizado: true,
        desparasitado: true,
        nivelEnergia: 4,
        compatibilidad: ['Niños', 'Casa con patio', 'Otros perros'],
        historiaClinica:
            'Rescatado en la zona norte de Cercado. Ingresó con desnutrición leve y fue rehabilitado satisfactoriamente. Cuenta con esquema completo de vacunación (Óctuple y Antirrábica), desparasitación interna/externa y cirugía de castración cicatrizada.',
        interesados: 34,
      ),
      MascotaAdopcion(
        id: 2,
        codigo: 'UF-CBBA-021',
        nombre: 'Luna',
        especie: 'Gato',
        raza: 'Persa',
        edad: '8 meses',
        sexo: 'Hembra',
        tamano: 'Pequeño',
        pesoKg: 3.2,
        estadoAdopcion: 'Adopción Urgente',
        sede: 'Refugio Temporal Unifranz',
        imagen: 'assets/images/Cepillargato.jpg',
        vacunado: true,
        esterilizado: true,
        desparasitado: true,
        nivelEnergia: 2,
        compatibilidad: ['Departamento', 'Adultos', 'Gatos'],
        historiaClinica:
            'Entregada voluntariamente por motivos de viaje. Es una felina dócil, educada en el uso de arenero y acostumbrada a espacios interiores. Negativa a Leucemia e Inmunodeficiencia Felina (FeLV/FIV), con vacuna Triple Felina vigente.',
        interesados: 52,
        isLiked: true,
        isSaved: true,
      ),
      MascotaAdopcion(
        id: 3,
        codigo: 'UF-CBBA-029',
        nombre: 'Toby',
        especie: 'Perro',
        raza: 'Pug',
        edad: '3 años',
        sexo: 'Macho',
        tamano: 'Pequeño',
        pesoKg: 7.8,
        estadoAdopcion: 'Disponible',
        sede: 'Campaña Zoonosis / Unifranz',
        imagen: 'assets/images/LOGO-FUNDACION-UNIFRANZ.png',
        vacunado: true,
        esterilizado: false,
        desparasitado: true,
        nivelEnergia: 2,
        compatibilidad: ['Departamento', 'Niños', 'Adultos mayores'],
        historiaClinica:
            'Paciente braquicéfalo rescatado en vía pública. Requiere limpieza interdiaria de pliegues faciales con solución antiséptica y paseos en horarios de baja radiación solar. Se entrega con compromiso de esterilización programada.',
        interesados: 19,
      ),
    ];
  }

  // Simulación de recepción desde el Panel Web (útil para demostración al tribunal)
  Future<void> _sincronizarConServidorWeb() async {
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Catálogo sincronizado con el Panel Web Fundación Unifranz',
        ),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  List<MascotaAdopcion> get _filteredPets {
    return _mascotas.where((pet) {
      final matchAnimal =
          selectedAnimal == 'Todos' || pet.especie == selectedAnimal;
      final matchBreed = selectedBreed == 'Todas' || pet.raza == selectedBreed;
      final matchSaved = !showOnlySaved || pet.isSaved;
      final query = searchQuery.toLowerCase().trim();
      final matchSearch =
          query.isEmpty ||
          pet.nombre.toLowerCase().contains(query) ||
          pet.raza.toLowerCase().contains(query) ||
          pet.codigo.toLowerCase().contains(query) ||
          pet.compatibilidad.any((c) => c.toLowerCase().contains(query));

      return matchAnimal && matchBreed && matchSaved && matchSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredPets;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        titleSpacing: 16,
        title: Row(
          children: [
            Image.asset(
              'assets/images/LOGO-FUNDACION-UNIFRANZ.png',
              height: 30,
              errorBuilder:
                  (_, __, ___) => const Icon(
                    Icons.volunteer_activism_rounded,
                    color: Color(0xFFE65100),
                  ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Adopción Responsable',
                    style: TextStyle(
                      color: Color(0xFF0F172A),
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                  Text(
                    'Red de Refugios • Fundación Unifranz',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // Botón para filtrar guardados
          IconButton(
            tooltip: 'Mis favoritos',
            icon: Icon(
              showOnlySaved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color:
                  showOnlySaved
                      ? const Color(0xFFE65100)
                      : const Color(0xFF334155),
            ),
            onPressed: () => setState(() => showOnlySaved = !showOnlySaved),
          ),
          // Botón para alternar vista compacta de lista o cuadrícula
          IconButton(
            tooltip: isGridView ? 'Vista de lista' : 'Vista en cuadrícula',
            icon: Icon(
              isGridView ? Icons.view_agenda_outlined : Icons.grid_view_rounded,
              color: const Color(0xFF334155),
            ),
            onPressed: () => setState(() => isGridView = !isGridView),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // CABECERA COMPACTA: BUSCADOR + FILTROS
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              children: [
                // Buscador compacto
                SizedBox(
                  height: 40,
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => searchQuery = val),
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText:
                          'Buscar por nombre, raza, código o aptitud (ej. Depto)...',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 12.5,
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        size: 18,
                        color: Color(0xFF64748B),
                      ),
                      suffixIcon:
                          searchQuery.isNotEmpty
                              ? IconButton(
                                icon: const Icon(Icons.close, size: 16),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => searchQuery = '');
                                },
                              )
                              : null,
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 0,
                        horizontal: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Píldoras de filtro de especie + contador de resultados
                Row(
                  children: [
                    _buildCompactCategoryPill('Todos', Icons.apps_rounded),
                    const SizedBox(width: 8),
                    _buildCompactCategoryPill('Perro', Icons.pets_rounded),
                    const SizedBox(width: 8),
                    _buildCompactCategoryPill('Gato', Icons.catching_pokemon),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${filtered.length} disponibles',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ),
                  ],
                ),

                // Sub-filtro de razas (solo aparece al elegir Perro o Gato)
                if (selectedAnimal != 'Todos') ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 30,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children:
                          breeds[selectedAnimal]!.map((raza) {
                            final isSelected = selectedBreed == raza;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(raza),
                                selected: isSelected,
                                visualDensity: VisualDensity.compact,
                                onSelected:
                                    (_) => setState(() => selectedBreed = raza),
                                selectedColor: const Color(0xFFE65100),
                                backgroundColor: const Color(0xFFF8FAFC),
                                labelStyle: TextStyle(
                                  fontSize: 11.5,
                                  color:
                                      isSelected
                                          ? Colors.white
                                          : const Color(0xFF334155),
                                  fontWeight:
                                      isSelected
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            );
                          }).toList(),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // CUERPO PRINCIPAL: LISTA COMPACTA O CUADRÍCULA
          Expanded(
            child: RefreshIndicator(
              color: const Color(0xFFE65100),
              onRefresh: _sincronizarConServidorWeb,
              child:
                  filtered.isEmpty
                      ? _buildEmptyState()
                      : isGridView
                      ? GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 0.72,
                            ),
                        itemCount: filtered.length,
                        itemBuilder:
                            (context, idx) => _buildGridCard(filtered[idx]),
                      )
                      : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        itemCount: filtered.length,
                        itemBuilder:
                            (context, idx) =>
                                _buildCompactListCard(filtered[idx]),
                      ),
            ),
          ),
        ],
      ),
    );
  }

  // Píldora compacta para filtrar especie
  Widget _buildCompactCategoryPill(String label, IconData icon) {
    final isSelected = selectedAnimal == label;
    return InkWell(
      onTap: () {
        setState(() {
          selectedAnimal = label;
          selectedBreed = 'Todas';
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? const Color(0xFF0F172A) : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? Colors.white : const Color(0xFF475569),
            ),
            const SizedBox(width: 5),
            Text(
              label == 'Todos' ? 'Todos' : '${label}s',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // DISEÑO 1: TARJETA HORIZONTAL COMPACTA Y PROFESIONAL (VISTA POR DEFECTO)
  // ==========================================================================
  Widget _buildCompactListCard(MascotaAdopcion pet) {
    final isUrgent = pet.estadoAdopcion.toLowerCase().contains('urgente');

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isUrgent ? Colors.amber.shade400 : Colors.grey.shade200,
          width: isUrgent ? 1.4 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _mostrarExpedienteCompleto(pet),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Miniatura de imagen con código e indicador de estado
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: _PetImageRenderer(
                      imageSource: pet.imagen,
                      width: 105,
                      height: 118,
                    ),
                  ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color:
                            isUrgent
                                ? const Color(0xFFD97706)
                                : const Color(0xFF15803D),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        isUrgent ? 'URGENTE' : 'DISPONIBLE',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(170),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        pet.codigo,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),

              // 2. Información densa y estructurada
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Fila: Nombre + Sexo + Favorito
                    Row(
                      children: [
                        Text(
                          pet.nombre,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          pet.sexo == 'Macho'
                              ? Icons.male_rounded
                              : Icons.female_rounded,
                          size: 16,
                          color:
                              pet.sexo == 'Macho' ? Colors.blue : Colors.pink,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '• ${pet.raza}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap:
                              () => setState(() => pet.isSaved = !pet.isSaved),
                          child: Icon(
                            pet.isSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 20,
                            color:
                                pet.isSaved
                                    ? const Color(0xFFE65100)
                                    : Colors.grey.shade400,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Fila Biométrica: Edad, Tamaño, Peso
                    Text(
                      '${pet.edad}  •  Tamaño ${pet.tamano}  •  ${pet.pesoKg} kg',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF475569),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Etiquetas Clínicas Compactas (Vacunas, Esterilización, Desparasitación)
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        if (pet.vacunado)
                          _buildMicroClinicalTag('Vacunado', Colors.teal),
                        if (pet.esterilizado)
                          _buildMicroClinicalTag('Esterilizado', Colors.indigo),
                        if (pet.desparasitado)
                          _buildMicroClinicalTag('Desparasitado', Colors.green),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Barra inferior de acciones rápidas
                    Row(
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              pet.isLiked = !pet.isLiked;
                              pet.isLiked
                                  ? pet.interesados++
                                  : pet.interesados--;
                            });
                          },
                          child: Row(
                            children: [
                              Icon(
                                pet.isLiked
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 16,
                                color:
                                    pet.isLiked
                                        ? Colors.redAccent
                                        : Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${pet.interesados}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () => _mostrarExpedienteCompleto(pet),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: const Text(
                            'Ver Ficha',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        ElevatedButton(
                          onPressed: () => _mostrarFormularioAdopcion(pet),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE65100),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Adoptar',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // DISEÑO 2: TARJETA EN CUADRÍCULA (CATÁLOGO DE 2 COLUMNAS)
  // ==========================================================================
  Widget _buildGridCard(MascotaAdopcion pet) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _mostrarExpedienteCompleto(pet),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                    child: _PetImageRenderer(
                      imageSource: pet.imagen,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.white.withAlpha(220),
                      child: Icon(
                        pet.sexo == 'Macho' ? Icons.male : Icons.female,
                        size: 16,
                        color: pet.sexo == 'Macho' ? Colors.blue : Colors.pink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${pet.nombre} (${pet.edad})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${pet.raza} • ${pet.tamano}',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    height: 28,
                    child: ElevatedButton(
                      onPressed: () => _mostrarFormularioAdopcion(pet),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE65100),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text(
                        'Postular',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMicroClinicalTag(String label, MaterialColor color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.shade200, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_rounded, size: 10, color: color.shade700),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color.shade800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      children: [
        const SizedBox(height: 90),
        Icon(Icons.pets_rounded, size: 56, color: Colors.grey.shade300),
        const SizedBox(height: 12),
        Center(
          child: Text(
            'No se encontraron mascotas con estos filtros',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // MODAL 1: EXPEDIENTE CLÍNICO Y BIOMÉTRICO COMPLETO DE LA MASCOTA
  // ==========================================================================
  void _mostrarExpedienteCompleto(MascotaAdopcion pet) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.82,
          maxChildSize: 0.94,
          minChildSize: 0.5,
          builder: (_, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cabecera del expediente
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _PetImageRenderer(
                          imageSource: pet.imagen,
                          width: 80,
                          height: 80,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'EXPEDIENTE: ${pet.codigo}',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${pet.nombre} (${pet.raza})',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            Text(
                              pet.sede,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 28),

                  // Matriz de parámetros biométricos
                  const Text(
                    'Parámetros Biométricos',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildBiometricBox('Edad', pet.edad, Icons.cake_outlined),
                      const SizedBox(width: 8),
                      _buildBiometricBox(
                        'Peso',
                        '${pet.pesoKg} kg',
                        Icons.monitor_weight_outlined,
                      ),
                      const SizedBox(width: 8),
                      _buildBiometricBox(
                        'Tamaño',
                        pet.tamano,
                        Icons.straighten_rounded,
                      ),
                      const SizedBox(width: 8),
                      _buildBiometricBox('Sexo', pet.sexo, Icons.pets_outlined),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Estado inmunológico y sanitario
                  const Text(
                    'Control Sanitario y Veterinario',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: [
                        _buildSanitaryRow(
                          'Esquema de Vacunación',
                          pet.vacunado,
                        ),
                        const Divider(height: 12),
                        _buildSanitaryRow(
                          'Esterilización Quirúrgica',
                          pet.esterilizado,
                        ),
                        const Divider(height: 12),
                        _buildSanitaryRow(
                          'Desparasitación Interna/Externa',
                          pet.desparasitado,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Nivel de energía y convivencia
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Nivel de Actividad Física',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Row(
                        children: List.generate(5, (i) {
                          return Icon(
                            Icons.bolt_rounded,
                            size: 18,
                            color:
                                i < pet.nivelEnergia
                                    ? Colors.amber.shade700
                                    : Colors.grey.shade300,
                          );
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Aptitud y Convivencia',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children:
                        pet.compatibilidad.map((item) {
                          return Chip(
                            label: Text(
                              item,
                              style: const TextStyle(fontSize: 12),
                            ),
                            backgroundColor: Colors.blueGrey.shade50,
                            visualDensity: VisualDensity.compact,
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Resumen clínico e historia
                  const Text(
                    ' Evaluación Clínica y Antecedentes',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    pet.historiaClinica,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.45,
                      color: Color(0xFF334155),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Botón de acción directa
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _mostrarFormularioAdopcion(pet);
                      },
                      icon: const Icon(
                        Icons.assignment_turned_in_rounded,
                        color: Colors.white,
                      ),
                      label: Text(
                        'Iniciar Postulación para ${pet.nombre}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 15,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE65100),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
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

  Widget _buildBiometricBox(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: const Color(0xFFE65100)),
            const SizedBox(height: 4),
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSanitaryRow(String title, bool completed) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 12.5)),
        Row(
          children: [
            Icon(
              completed ? Icons.verified_rounded : Icons.schedule_rounded,
              size: 16,
              color: completed ? Colors.green.shade700 : Colors.amber.shade800,
            ),
            const SizedBox(width: 4),
            Text(
              completed ? 'Verificado' : 'Programado',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color:
                    completed ? Colors.green.shade700 : Colors.amber.shade800,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ==========================================================================
  // MODAL 2: FORMULARIO VALIDADO DE SOLICITUD DE ADOPCIÓN
  // ==========================================================================
  void _mostrarFormularioAdopcion(MascotaAdopcion pet) {
    final formKey = GlobalKey<FormState>();
    final nombreCtrl = TextEditingController();
    final ciCtrl = TextEditingController();
    final telefonoCtrl = TextEditingController();
    final direccionCtrl = TextEditingController();
    String tipoVivienda = 'Casa con patio cerrado';
    bool aceptaSeguimiento = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.assignment_ind_rounded,
                            color: Color(0xFFE65100),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Solicitud de Adopción • ${pet.nombre} (${pet.codigo})',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Completa tus datos para evaluación por la Fundación Unifranz conforme a la Ley N.º 700 de Tenencia Responsable.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: nombreCtrl,
                        decoration: _inputStyle(
                          'Nombre completo del solicitante',
                          Icons.person_outline,
                        ),
                        validator:
                            (v) =>
                                (v == null || v.trim().length < 3)
                                    ? 'Ingrese su nombre completo'
                                    : null,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: ciCtrl,
                              decoration: _inputStyle(
                                'C.I. / Documento',
                                Icons.badge_outlined,
                              ),
                              validator:
                                  (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Requerido'
                                          : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: telefonoCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: _inputStyle(
                                'Celular / WhatsApp',
                                Icons.phone_outlined,
                              ),
                              validator:
                                  (v) =>
                                      (v == null || v.trim().length < 7)
                                          ? 'Número inválido'
                                          : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: direccionCtrl,
                        decoration: _inputStyle(
                          'Zona / Dirección en Cochabamba',
                          Icons.location_on_outlined,
                        ),
                        validator:
                            (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? 'Ingrese su zona o barrio'
                                    : null,
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: tipoVivienda,
                        decoration: _inputStyle(
                          'Condición de vivienda',
                          Icons.home_work_outlined,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Casa con patio cerrado',
                            child: Text(
                              'Casa con patio cerrado',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'Departamento propio / permitido',
                            child: Text(
                              'Departamento (Mascotas permitidas)',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null)
                            setModalState(() => tipoVivienda = val);
                        },
                      ),
                      const SizedBox(height: 8),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        value: aceptaSeguimiento,
                        activeColor: const Color(0xFFE65100),
                        title: const Text(
                          'Acepto seguimiento veterinario periódico y controles de bienestar por parte de la Fundación.',
                          style: TextStyle(fontSize: 11.5),
                        ),
                        onChanged:
                            (val) => setModalState(
                              () => aceptaSeguimiento = val ?? false,
                            ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed:
                              !aceptaSeguimiento
                                  ? null
                                  : () {
                                    if (formKey.currentState!.validate()) {
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          backgroundColor:
                                              Colors.green.shade800,
                                          behavior: SnackBarBehavior.floating,
                                          content: Text(
                                            'Solicitud registrada para ${pet.nombre} (${pet.codigo}). Fundación Unifranz se comunicará al ${telefonoCtrl.text}.',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                          icon: const Icon(
                            Icons.send_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Enviar Postulación Formal',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE65100),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  InputDecoration _inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(fontSize: 12.5),
      prefixIcon: Icon(icon, size: 18),
      isDense: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}

// ============================================================================
// 3. RENDERIZADOR INTELIGENTE DE IMÁGENES (Assets, URL Web o Base64)
// ============================================================================
class _PetImageRenderer extends StatelessWidget {
  final String imageSource;
  final double width;
  final double height;

  const _PetImageRenderer({
    required this.imageSource,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Si viene desde el Panel Web como URL (http / https)
    if (imageSource.startsWith('http')) {
      return Image.network(
        imageSource,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }

    // 2. Si viene por WebSockets en formato Base64
    if (imageSource.startsWith('data:image') || imageSource.length > 200) {
      try {
        final cleanBase64 =
            imageSource.contains(',')
                ? imageSource.split(',').last
                : imageSource;
        return Image.memory(
          base64Decode(cleanBase64),
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _placeholder(),
        );
      } catch (_) {
        return _placeholder();
      }
    }

    // 3. Por defecto carga desde los Assets locales
    return Image.asset(
      imageSource,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFE2E8F0),
      child: const Icon(Icons.pets_rounded, color: Color(0xFF94A3B8), size: 32),
    );
  }
}
