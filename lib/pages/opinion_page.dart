import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class OpinionsPage extends StatefulWidget {
  const OpinionsPage({super.key});

  @override
  State<OpinionsPage> createState() => _OpinionsPageState();
}

class _OpinionsPageState extends State<OpinionsPage> {
  final TextEditingController _centerNameController = TextEditingController();
  double _rating = 0;
  final List<Map<String, dynamic>> _opinions = [];

  Future<void> _submitOpinion() async {
    final centerName = _centerNameController.text;

    if (centerName.isNotEmpty && _rating > 0) {
      final Map<String, dynamic> opinionData = {
        'nombre_centro': centerName,
        'calificacion': _rating.toInt(),
      };

      final response = await http.post(
        Uri.parse('http://<save_pets_backend>/registrar_opinion'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(opinionData),
      );

      if (response.statusCode == 200) {
        setState(() {
          _opinions.add(opinionData);
          _centerNameController.clear();
          _rating = 0;
        });
      } else {
        _mostrarError(
          'Error al registrar opinión. Código: ${response.statusCode}',
        );
      }
    }
  }

  void _mostrarError(String mensaje) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Error'),
            content: Text(mensaje),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cerrar'),
              ),
            ],
          ),
    );
  }

  @override
  void dispose() {
    _centerNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Opiniones sobre Centros de Belleza'),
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
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _centerNameController,
              decoration: const InputDecoration(
                labelText: 'Nombre del Centro de Belleza',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Calificación:'),
                const SizedBox(width: 8),
                for (int i = 1; i <= 5; i++)
                  IconButton(
                    icon: Icon(
                      i <= _rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                    onPressed: () => setState(() => _rating = i.toDouble()),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _submitOpinion,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
              ),
              child: const Text('Enviar Opinión'),
            ),
            const SizedBox(height: 20),
            const Divider(),
            const Text(
              'Opiniones Registradas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: _opinions.length,
                itemBuilder: (context, index) {
                  final opinion = _opinions[index];
                  return ListTile(
                    title: Text(opinion['nombre_centro']),
                    subtitle: Row(
                      children: List.generate(
                        5,
                        (i) => Icon(
                          i < opinion['calificacion']
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 20,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
