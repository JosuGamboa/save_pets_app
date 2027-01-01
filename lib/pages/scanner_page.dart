import 'dart:io';
import 'dart:convert'; // Para convertir el Base64 final a imagen
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:save_pets/services/gemini_http_service.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  File? _image;
  String? _webImagePath;
  Uint8List? _webImageBytes;
  bool _isAnalyzing = false;
  bool _showResult = false;
  String? _resultadoIA; // Aquí guardaremos el Base64 de la imagen generada

  String _selectedStyle = 'Corte de Verano';
  TextEditingController _promptController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        Uint8List? bytes;
        if (kIsWeb) {
          bytes = await pickedFile.readAsBytes();
        }

        setState(() {
          if (kIsWeb) {
            _image = null;
            _webImagePath = pickedFile.path;
            _webImageBytes = bytes;
          } else {
            _image = File(pickedFile.path);
          }
          _showResult = false;
          _resultadoIA = null;
        });
      }
    } catch (e) {
      debugPrint("Error seleccionando imagen: $e");
    }
  }

  void _iniciarProcesoIA() async {
    if (_image == null && _webImagePath == null) return;

    final estiloFinal =
        _promptController.text.isNotEmpty
            ? _promptController.text
            : _selectedStyle;

    print("Estilo que se enviará a la IA: $estiloFinal");

    setState(() {
      _isAnalyzing = true;
      _showResult = false;
      _resultadoIA = null;
    });

    try {
      Uint8List imageBytes;
      if (kIsWeb && _webImageBytes != null) {
        imageBytes = _webImageBytes!;
      } else {
        imageBytes = await _image!.readAsBytes();
      }

      // Llamamos a nuestro puente (que ahora tiene el filtro de animal)
      final resultadoBase64 = await GeminiHttpService.generatePetStyleImage(
        promptUsuario: estiloFinal,
        imageBytes: imageBytes,
      );

      if (mounted) {
        setState(() {
          _isAnalyzing = false;

          if (resultadoBase64 != null) {
            _resultadoIA = resultadoBase64;
            _showResult = true;
          } else {
            // 🔥 AQUÍ MANEJAMOS EL RECHAZO (Si no es perro o hay error)
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  '⚠️ No se pudo generar el look. Asegúrate de que la foto sea de un PERRO.',
                ),
                backgroundColor: Colors.redAccent,
                duration: Duration(seconds: 4),
              ),
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
      print("Error con Gemini: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'IA Pet Stylist',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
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
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStepHeader("1", "Sube la foto de tu mascota"),
            const SizedBox(height: 16),
            _buildImagePickerArea(),

            const SizedBox(height: 32),

            _buildStepHeader("2", "Describe el corte de pelo que deseas"),
            const SizedBox(height: 16),
            _buildPromptInput(),

            const SizedBox(height: 40),

            _buildGenerateButton(),

            const SizedBox(height: 32),

            if (_isAnalyzing) _buildLoadingOverlay(),
            if (_showResult) _buildResultSection(),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildStepHeader(String number, String title) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Color(0xFF1976D2),
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF334155),
          ),
        ),
      ],
    );
  }

  Widget _buildImagePickerArea() {
    return GestureDetector(
      onTap: () => _showSourceOptions(),
      child: Container(
        width: double.infinity,
        height: 250,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
          border: Border.all(
            color:
                (_image != null || _webImagePath != null)
                    ? Colors.blue.withOpacity(0.3)
                    : Colors.transparent,
            width: 2,
          ),
        ),
        child:
            (kIsWeb && _webImagePath != null)
                ? ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Image.network(_webImagePath!, fit: BoxFit.cover),
                )
                : (_image != null)
                ? ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Image.file(_image!, fit: BoxFit.cover),
                )
                : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_a_photo_rounded,
                      size: 50,
                      color: Colors.blue[200],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Toca para añadir una foto clara",
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
      ),
    );
  }

  Widget _buildPromptInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _promptController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText:
                "Ej: corte teddy bear, orejas redondeadas, pelo corto en el cuerpo...",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            prefixIcon: const Icon(Icons.edit),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            "Consejo: Puedes describir largo, forma, textura o estilo específico.",
            style: TextStyle(fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildGenerateButton() {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient:
            (_image != null || _webImagePath != null)
                ? const LinearGradient(
                  colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
                )
                : null,
      ),
      child: ElevatedButton.icon(
        onPressed:
            ((_image != null || _webImagePath != null) && !_isAnalyzing)
                ? _iniciarProcesoIA
                : null,
        icon: const Icon(Icons.auto_awesome_rounded),
        label: const Text(
          "GENERAR LOOK CON IA",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Center(
      child: Column(
        children: [
          const CircularProgressIndicator(strokeWidth: 3),
          const SizedBox(height: 16),
          Text(
            "La IA está trabajando...",
            style: TextStyle(
              color: Colors.blue[800],
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            "Analizando la foto y creando un modelo único",
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildResultSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.green.withOpacity(0.3), width: 2),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.green),
              SizedBox(width: 8),
              Text(
                "¡Look Generado!",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // MOSTRAR LA IMAGEN GENERADA
          if (_resultadoIA != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.memory(
                base64Decode(_resultadoIA!),
                height: 350,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              alignment: Alignment.center,
              child: const Text(
                "Error: No se pudo generar la imagen. Asegúrate de subir la foto de un PERRO.",
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }

  void _showSourceOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder:
          (context) => Container(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "¿Desde dónde quieres la foto?",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildSourceButton(
                      Icons.camera_alt_rounded,
                      "Cámara",
                      ImageSource.camera,
                    ),
                    _buildSourceButton(
                      Icons.photo_library_rounded,
                      "Galería",
                      ImageSource.gallery,
                    ),
                  ],
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildSourceButton(IconData icon, String label, ImageSource source) {
    return Column(
      children: [
        IconButton.filledTonal(
          onPressed: () {
            Navigator.pop(context);
            _pickImage(source);
          },
          icon: Icon(icon, size: 30),
          style: IconButton.styleFrom(padding: const EdgeInsets.all(20)),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
