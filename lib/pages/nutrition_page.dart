import 'package:flutter/material.dart';

class NutritionPage extends StatefulWidget {
  const NutritionPage({super.key});

  @override
  State<NutritionPage> createState() => _NutritionPageState();
}

class _NutritionPageState extends State<NutritionPage> {
  String selectedAnimal = 'Todos';
  String selectedBreed = 'Todas';

  final Map<String, List<String>> breeds = {
    'Perro': ['Todas', 'Labrador', 'Pug', 'Pastor Alemán', 'Otro'],
    'Gato': ['Todas', 'Persa', 'Siamés', 'Maine Coon', 'Otro'],
  };

  // 📝 Base de datos de "Publicaciones" enfocadas en Nutrición
  final List<Map<String, dynamic>> _posts = [
    {
      'id': 1,
      'animal': 'Perro',
      'raza': 'Labrador',
      'autor': 'NutriPet CBBA',
      'ubicacion': 'Tips de Alimentación',
      'avatarColor': Colors.green,
      'imagen': 'assets/images/perrocomida.jpg',
      'likes': 512,
      'isLiked': false,
      'isSaved': true,
      'categoria': 'Control de Peso',
      'iconoCategoria': Icons.scale_rounded,
      'colorCategoria': Colors.orange,
      'descripcion':
          'El sobrepeso en perros grandes como el Labrador afecta gravemente sus articulaciones. ⚖️🐕\n\n📌 Reglas de oro:\n• Pesa su ración diaria, no calcules "a ojo".\n• Evita darle sobras de comida humana.\n• Si notas que no tiene "cintura" visible, es hora de ajustar la dieta.\n\nRecuerda que el amor no se demuestra sobrealimentando a tu mascota.',
      'accionTexto': 'Calcular Porción Ideal',
      'accionIcono': Icons.calculate_outlined,
    },
    {
      'id': 2,
      'animal': 'Gato',
      'raza': 'Persa',
      'autor': 'Fundación Unifranz',
      'ubicacion': 'Salud Felina',
      'avatarColor': Colors.purple,
      'imagen': 'assets/images/gatocomida.jpg',
      'likes': 890,
      'isLiked': true,
      'isSaved': false,
      'categoria': 'Hidratación',
      'iconoCategoria': Icons.water_drop_rounded,
      'colorCategoria': Colors.blue,
      'descripcion':
          '¡Los gatos no toman suficiente agua por naturaleza! 💧🐱\n\nEn estado salvaje, obtienen el agua de sus presas. Al comer solo croquetas secas, sus riñones sufren a largo plazo.\n\n📌 Tip vital: Incorpora alimento húmedo (sobres o latas) al menos 3 veces por semana para proteger su sistema renal y prevenir cálculos.',
      'accionTexto': 'Ver Opciones de Alimento Húmedo',
      'accionIcono': Icons.shopping_basket_outlined,
    },
    {
      'id': 3,
      'animal': 'Perro',
      'raza': 'Todas',
      'autor': 'Zoonosis Cochabamba',
      'ubicacion': 'Alerta Médica',
      'avatarColor': Colors.redAccent,
      'imagen':
          'assets/images/LOGO-FUNDACION-UNIFRANZ.png', // Puedes cambiarla por una foto de alerta o comida prohibida
      'likes': 1204,
      'isLiked': false,
      'isSaved': true,
      'categoria': 'Peligro',
      'iconoCategoria': Icons.warning_rounded,
      'colorCategoria': Colors.red,
      'descripcion':
          '🚨 ALIMENTOS TÓXICOS PARA TU MASCOTA 🚨\n\nNunca, bajo ninguna circunstancia, compartas esto con tu perro o gato:\n❌ Chocolate (el cacao es veneno para ellos).\n❌ Uvas y pasas (causan falla renal).\n❌ Cebolla y ajo (destruyen sus glóbulos rojos).\n❌ Huesos cocidos (se astillan y perforan el estómago).\n\nAnte cualquier ingesta accidental, acude de inmediato al veterinario.',
      'accionTexto': 'Descargar Lista de Prohibidos',
      'accionIcono': Icons.download_rounded,
    },
  ];

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filteredPosts =
        _posts.where((post) {
          bool animalMatch =
              selectedAnimal == 'Todos' || post['animal'] == selectedAnimal;
          bool breedMatch =
              selectedBreed == 'Todas' ||
              post['raza'] == selectedBreed ||
              post['raza'] == 'Todas';
          return animalMatch && breedMatch;
        }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        shadowColor: Colors.black12,
        title: const Text(
          'Alimentación y Nutrición',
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
          // 1. ZONA DE FILTROS TIPO "HISTORIAS"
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
                        Icons.restaurant_menu_rounded,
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

          // 3. EL FEED (LISTA DE PUBLICACIONES NUTRICIONALES)
          Expanded(
            child:
                filteredPosts.isEmpty
                    ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.fastfood_outlined,
                            size: 64,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No hay dietas para este filtro aún 🥩',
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
                        return NutritionPostCard(post: filteredPosts[index]);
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
                        colors: [Colors.green, Colors.teal],
                      ) // Colores más "saludables/nutrición"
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
// WIDGET INDEPENDIENTE PARA CADA POST DE NUTRICIÓN
// =====================================================================
class NutritionPostCard extends StatefulWidget {
  final Map<String, dynamic> post;

  const NutritionPostCard({super.key, required this.post});

  @override
  State<NutritionPostCard> createState() => _NutritionPostCardState();
}

class _NutritionPostCardState extends State<NutritionPostCard> {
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
              ? 'Dieta guardada en colecciones 📝'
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
                    Icons.restaurant_rounded,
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

          // IMAGEN CON ETIQUETA (BADGE) NUTRICIONAL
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
                          Icons.broken_image_rounded,
                          size: 50,
                          color: Colors.grey,
                        ),
                      ),
                    ),
              ),
              Positioned(
                top: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(180),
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

          // BARRA DE INTERACCIÓN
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

                // 🔥 CALL TO ACTION NUTRICIONAL (Botón Verde)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Accediendo a: ${widget.post['accionTexto']}... 🍎',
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
                      foregroundColor:
                          Colors
                              .teal
                              .shade700, // Color verde relacionado con nutrición
                      side: BorderSide(color: Colors.teal.shade700),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                Text(
                  'Ver los 18 comentarios',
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
