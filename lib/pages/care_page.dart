import 'package:flutter/material.dart';

class CarePage extends StatefulWidget {
  const CarePage({super.key});

  @override
  State<CarePage> createState() => _CarePageState();
}

class _CarePageState extends State<CarePage> {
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
        title: const Text('Cuidado e Higiene'),
        backgroundColor: const Color.fromARGB(255, 2, 30, 244),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Image.asset(
              'assets/images/LOGO-FUNDACION-UNIFRANZ.png',
              height: 1000,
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

            // Resultados
            if (selectedAnimal == 'Perro' && selectedBreed != null)
              _buildCareCard(
                title: '🐶 Cuidado e Higiene - ${selectedBreed!}',
                description:
                    '• Baño cada 3-4 semanas con shampoo especial.\n'
                    '• Limpieza de oídos semanal.\n'
                    '• Cepillado según el tipo de pelo.\n'
                    '• Corte de uñas cada 2-4 semanas.\n'
                    '• Revisión dental frecuente.',
                imagePath: 'assets/images/cepilladoperro.jpg',
              ),

            if (selectedAnimal == 'Gato' && selectedBreed != null)
              _buildCareCard(
                title: '🐱 Cuidado e Higiene - ${selectedBreed!}',
                description:
                    '• Se limpian solos, pero puedes cepillarlos regularmente.\n'
                    '• Baño solo si es necesario (cada 1-2 meses).\n'
                    '• Limpieza diaria de caja de arena.\n'
                    '• Corte de uñas cada 3-4 semanas.\n'
                    '• Revisión de oídos y dientes periódica.',
                imagePath: 'assets/images/Cepillargato.jpg',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCareCard({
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
