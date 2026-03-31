import 'package:flutter/material.dart';

class NutritionPage extends StatefulWidget {
  const NutritionPage({super.key});

  @override
  State<NutritionPage> createState() => _NutritionPageState();
}

class _NutritionPageState extends State<NutritionPage> {
  String? selectedAnimal;
  String? selectedBreed;

  final Map<String, List<String>> breeds = {
    'Perro': ['Labrador', 'Pug', 'Pastor Alemán', 'Otro'],
    'Gato': ['Persa', 'Siamés', 'Maine Coon', 'Otro'],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alimentación y Nutrición'),
        backgroundColor: const Color.fromARGB(255, 2, 30, 244),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Image.asset(
              'assets/images/LOGO-FUNDACION-UNIFRANZ.png',
              height: 35,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      '🔎 Filtro de búsqueda',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Selección de animal
                    Row(
                      children: [
                        const Icon(Icons.pets, color: Colors.blueAccent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              labelText: 'Selecciona tu mascota',
                              border: OutlineInputBorder(),
                            ),
                            value: selectedAnimal,
                            items:
                                ['Perro', 'Gato'].map((animal) {
                                  return DropdownMenuItem(
                                    value: animal,
                                    child: Text(animal),
                                  );
                                }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedAnimal = value;
                                selectedBreed = null;
                              });
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Selección de raza
                    if (selectedAnimal != null)
                      Row(
                        children: [
                          const Icon(Icons.search, color: Colors.orangeAccent),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              decoration: const InputDecoration(
                                labelText: 'Selecciona la raza',
                                border: OutlineInputBorder(),
                              ),
                              value: selectedBreed,
                              items:
                                  breeds[selectedAnimal]!.map((raza) {
                                    return DropdownMenuItem(
                                      value: raza,
                                      child: Text(raza),
                                    );
                                  }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedBreed = value;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Resultados de nutrición
            if (selectedAnimal == 'Perro' && selectedBreed != null)
              _buildNutritionCard(
                title: '🐶 Alimentación - ${selectedBreed!}',
                description:
                    '• Usa croquetas balanceadas según la edad (cachorro, adulto, senior).\n'
                    '• No des alimentos humanos como chocolate, cebolla o huesos cocidos.\n'
                    '• Agua fresca siempre disponible.\n'
                    '• Consulta al veterinario para elegir el mejor alimento.',
                imagePath: 'assets/images/perrocomida.jpg',
              ),

            if (selectedAnimal == 'Gato' && selectedBreed != null)
              _buildNutritionCard(
                title: '🐱 Alimentación - ${selectedBreed!}',
                description:
                    '• Usa alimento balanceado para gatos, según su etapa de vida.\n'
                    '• No les des leche de vaca.\n'
                    '• Agua limpia siempre disponible.\n'
                    '• Algunas razas requieren dieta especializada (consulta al veterinario).',
                imagePath: 'assets/images/gatocomida.jpg',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionCard({
    required String title,
    required String description,
    required String imagePath,
  }) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(description, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(imagePath, height: 180, fit: BoxFit.cover),
            ),
          ],
        ),
      ),
    );
  }
}
