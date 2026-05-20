import 'package:flutter/material.dart';

class CarePage extends StatefulWidget {
  const CarePage({super.key});

  @override
  State<CarePage> createState() => _CarePageState();
}

class _CarePageState extends State<CarePage> {
  String selectedAnimal = 'Todos';
  String selectedBreed = 'Todas';

  final Map<String, List<String>> breeds = {
    'Perro': ['Todas', 'Labrador', 'Pug', 'Pastor Alemán', 'Otro'],
    'Gato': ['Todas', 'Persa', 'Siamés', 'Maine Coon', 'Otro'],
  };

  // 📝 Base de datos enriquecida con interactividad y CTAs de Salud
  final List<Map<String, dynamic>> _posts = [
    {
      'id': 1,
      'animal': 'Perro',
      'raza': 'Labrador',
      'autor': 'Zoonosis Cochabamba',
      'ubicacion': 'Cochabamba, Bolivia',
      'avatarColor': Colors.blue,
      'imagen': 'assets/images/cepilladoperro.jpg',
      'likes': 342,
      'isLiked': false,
      'isSaved': false,
      'categoria': 'Higiene',
      'iconoCategoria': Icons.wash_rounded,
      'colorCategoria': Colors.cyan,
      'descripcion':
          'El cuidado regular es fundamental para tu peludo. 🐶✨\n\n📌 Tips de hoy:\n• Baño cada 3-4 semanas con shampoo especial.\n• Limpieza de oídos semanal para evitar infecciones.\n• Cepillado diario según el tipo de pelo.\n• Corte de uñas cada 2-4 semanas.\n\nEvita usar shampoo para humanos, ya que el pH es diferente y puede dañar su piel.',
      'accionTexto': 'Comprar Kit de Baño',
      'accionIcono': Icons.shopping_bag_outlined,
    },
    {
      'id': 2,
      'animal': 'Gato',
      'raza': 'Persa',
      'autor': 'Fundación Unifranz',
      'ubicacion': 'Clínica Veterinaria',
      'avatarColor': Colors.orange,
      'imagen':
          'assets/images/Cepillargato.jpg', // Asegúrate de tener esta imagen
      'likes': 856,
      'isLiked': true, // Viene con like por defecto para demostración
      'isSaved': true,
      'categoria': 'Salud',
      'iconoCategoria': Icons.medical_services_rounded,
      'colorCategoria': Colors.redAccent,
      'descripcion':
          'Los michis son muy limpios, pero necesitan nuestra ayuda médica. 🐱💖\n\n📌 Recordatorio de Vacunación:\n• Triple Felina anual.\n• Desparasitación cada 3 meses.\n• Revisión renal a partir de los 7 años.\n\nNo esperes a que tu gato muestre síntomas de dolor, ellos son expertos en ocultarlo.',
      'accionTexto': 'Agendar Vacunación',
      'accionIcono': Icons.calendar_month_rounded,
    },
    {
      'id': 3,
      'animal': 'Perro',
      'raza': 'Pug',
      'autor': 'Dr. Pet Care',
      'ubicacion': 'Tips Veterinarios',
      'avatarColor': Colors.green,
      'imagen':
          'assets/images/LOGO-FUNDACION-UNIFRANZ.png', // Reemplaza con una foto de dientes/pug
      'likes': 124,
      'isLiked': false,
      'isSaved': false,
      'categoria': 'Estética',
      'iconoCategoria': Icons.content_cut_rounded,
      'colorCategoria': Colors.purple,
      'descripcion':
          'Atención dueños de razas braquicéfalas (Pugs, Bulldogs). 🚨\n\nLas arrugas de su rostro acumulan humedad y bacterias. Debes limpiar los pliegues con toallitas especiales al menos 3 veces por semana y secar perfectamente para evitar dermatitis severas.',
      'accionTexto': 'Ver Video Tutorial',
      'accionIcono': Icons.play_circle_outline_rounded,
    },
  ];

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filteredPosts =
        _posts.where((post) {
          bool animalMatch =
              selectedAnimal == 'Todos' || post['animal'] == selectedAnimal;
          bool breedMatch =
              selectedBreed == 'Todas' || post['raza'] == selectedBreed;
          return animalMatch && breedMatch;
        }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Fondo un poco más suave
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        shadowColor: Colors.black12,
        title: const Text(
          'Comunidad y Salud',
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
      body: Column(
        children: [
          // 1. ZONA DE FILTROS (HISTORIAS)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _buildStoryFilter(
                        'Todos',
                        Icons.grid_view_rounded,
                        Colors.grey.shade600,
                      ),
                      const SizedBox(width: 20),
                      _buildStoryFilter('Perro', Icons.pets, Colors.blue),
                      const SizedBox(width: 20),
                      _buildStoryFilter(
                        'Gato',
                        Icons.catching_pokemon,
                        Colors.orange,
                      ),
                    ],
                  ),
                ),

                // 2. SUB-FILTROS DE RAZA (CHIPS)
                if (selectedAnimal != 'Todos') ...[
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children:
                          breeds[selectedAnimal]!.map((raza) {
                            bool isSelected = selectedBreed == raza;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: ChoiceChip(
                                label: Text(raza),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() => selectedBreed = raza);
                                },
                                selectedColor: const Color(0xFF1E293B),
                                labelStyle: TextStyle(
                                  color:
                                      isSelected
                                          ? Colors.white
                                          : Colors.black87,
                                  fontWeight:
                                      isSelected
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                ),
                                backgroundColor: Colors.white,
                                side: BorderSide(
                                  color:
                                      isSelected
                                          ? Colors.transparent
                                          : Colors.grey.shade300,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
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

          // 3. EL FEED (LISTA DE PUBLICACIONES)
          Expanded(
            child:
                filteredPosts.isEmpty
                    ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 64,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No hay tips para este filtro aún 🐾',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    )
                    : ListView.builder(
                      itemCount: filteredPosts.length,
                      itemBuilder: (context, index) {
                        // Usamos un widget separado para mantener el estado de los likes indiviualmente
                        return PostCard(post: filteredPosts[index]);
                      },
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoryFilter(String title, IconData icon, Color color) {
    bool isSelected = selectedAnimal == title;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedAnimal = title;
          selectedBreed = 'Todas';
        });
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient:
                  isSelected
                      ? const LinearGradient(
                        colors: [Colors.orange, Colors.redAccent],
                      )
                      : null,
              border:
                  isSelected
                      ? null
                      : Border.all(color: Colors.grey.shade300, width: 2),
            ),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: CircleAvatar(
                radius: 30,
                backgroundColor: color.withAlpha(20),
                child: Icon(icon, size: 28, color: color),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? Colors.black : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// WIDGET INDEPENDIENTE PARA CADA POST (Maneja su propio estado de animaciones)
// =====================================================================
class PostCard extends StatefulWidget {
  final Map<String, dynamic> post;

  const PostCard({super.key, required this.post});

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool isExpanded = false;

  void toggleLike() {
    setState(() {
      widget.post['isLiked'] = !widget.post['isLiked'];
      widget.post['isLiked'] ? widget.post['likes']++ : widget.post['likes']--;
    });
  }

  void toggleSave() {
    setState(() {
      widget.post['isSaved'] = !widget.post['isSaved'];
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.post['isSaved']
              ? 'Guardado en tus colecciones 📌'
              : 'Eliminado de guardados',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER DEL POST
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: widget.post['avatarColor'],
                  child: const Icon(
                    Icons.local_hospital_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.post['autor'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        widget.post['ubicacion'],
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
              ],
            ),
          ),

          // IMAGEN CON ETIQUETA (BADGE)
          Stack(
            children: [
              Image.asset(
                widget.post['imagen'],
                width: double.infinity,
                height: 350,
                fit: BoxFit.cover,
                errorBuilder:
                    (context, error, stackTrace) => Container(
                      height: 350,
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: Icon(
                          Icons.image_not_supported,
                          size: 50,
                          color: Colors.grey,
                        ),
                      ),
                    ),
              ),
              // BADGE DE CATEGORÍA MÁS PROFESIONAL
              Positioned(
                top: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(
                      180,
                    ), // Fondo semi-transparente
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 4),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        widget.post['iconoCategoria'],
                        color: widget.post['colorCategoria'],
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.post['categoria'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // BARRA DE INTERACCIÓN (Interactiva real)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    widget.post['isLiked']
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color:
                        widget.post['isLiked']
                            ? Colors.redAccent
                            : Colors.black87,
                    size: 28,
                  ),
                  onPressed: toggleLike,
                ),
                IconButton(
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 26),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.send_outlined, size: 26),
                  onPressed: () {},
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    widget.post['isSaved']
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color:
                        widget.post['isSaved']
                            ? const Color(0xFF1E293B)
                            : Colors.black87,
                    size: 28,
                  ),
                  onPressed: toggleSave,
                ),
              ],
            ),
          ),

          // CONTENIDO DEL POST
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.post['likes']} Me gusta',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),

                // TEXTO EXPANDIBLE
                GestureDetector(
                  onTap: () => setState(() => isExpanded = !isExpanded),
                  child: RichText(
                    maxLines: isExpanded ? null : 2,
                    overflow:
                        isExpanded
                            ? TextOverflow.visible
                            : TextOverflow.ellipsis,
                    text: TextSpan(
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 14,
                        height: 1.4,
                      ),
                      children: [
                        TextSpan(
                          text: '${widget.post['autor']} ',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(text: widget.post['descripcion']),
                      ],
                    ),
                  ),
                ),
                if (!isExpanded)
                  GestureDetector(
                    onTap: () => setState(() => isExpanded = true),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        'Ver más...',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 16),

                // 🔥 CALL TO ACTION (Botón de acción de salud)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Abriendo: ${widget.post['accionTexto']}... 🚀',
                          ),
                        ),
                      );
                    },
                    icon: Icon(widget.post['accionIcono'], size: 20),
                    label: Text(
                      widget.post['accionTexto'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1976D2),
                      side: const BorderSide(color: Color(0xFF1976D2)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                Text(
                  'Ver los 24 comentarios',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
