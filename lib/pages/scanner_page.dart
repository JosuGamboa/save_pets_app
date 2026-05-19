import 'dart:io';
//para ajustar y validar imagenes
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  File? _image;
  String? _webImagePath; // para guardar la ruta en Web
  bool _isAnalyzing = false;
  bool _showResult = false;
  //  legacy - fallback por compatibilidad (no eliminar)
  String _selectedStyle = 'Corte de Verano';
  TextEditingController _promptController = TextEditingController();
  Uint8List? _generatedImageBytes;
  
  // Lista de estilos disponibles    anterior codigo comentado  para elegir la opcion de estilo 
  /*final List<Map<String, dynamic>> _estilos = [
    {
      'nombre': 'Corte de Verano',
      'icon': Icons.wb_sunny_rounded,
      'color': Colors.orange,
    },
    {
      'nombre': 'Estilo de Gala',
      'icon': Icons.auto_awesome_rounded,
      'color': Colors.purple,
    },
    {
      'nombre': 'Ropa de Invierno',
      'icon': Icons.ac_unit_rounded,
      'color': Colors.blue,
    },
    {
      'nombre': 'Disfraz Fun',
      'icon': Icons.emoji_events_rounded,
      'color': Colors.pink,
    },
  ];*/

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,

        // 🔧 Tamaño controlado para que se vea completa
        maxWidth: 1024,
        maxHeight: 1024,

        imageQuality: 90,
      );

      if (pickedFile != null) {

        // Leer bytes
        Uint8List imageBytes =
            await pickedFile.readAsBytes();

        // Decodificar imagen
        img.Image? original =
            img.decodeImage(imageBytes);

        if (original == null) {
          debugPrint("No se pudo leer la imagen");
          return;
        }

        // 🔧 Convertir SIEMPRE a PNG
        Uint8List pngBytes =
            Uint8List.fromList(
                img.encodePng(original));

        // Guardar PNG temporal
        final tempDir =
            Directory.systemTemp;

        final pngFile = File(
        '${tempDir.path}/image_${DateTime.now().millisecondsSinceEpoch}.png',
        );

        await pngFile.writeAsBytes(pngBytes);

        setState(() {

          if (kIsWeb) {
            _image = null;
            _webImagePath = pickedFile.path;
          } else {

            // ahora siempre será PNG
            _image = pngFile;

          }

          _showResult = false;
        });
      }

    } catch (e) {

      debugPrint(
          "Error seleccionando imagen: $e");

    }
  }

     //

    void _iniciarProcesoIA() async {
      if (_image == null && _webImagePath == null) return;

      // 👉 Prompt
      final estiloFinal = _promptController.text.isNotEmpty
          ? _promptController.text
          : _selectedStyle;

      print("Estilo que se enviará a la IA: $estiloFinal");

      setState(() {
        _isAnalyzing = true;
        _showResult = false;
      });

      try {
        Uint8List? originalBytes;

        // 🌐 WEB
        if (kIsWeb && _webImagePath != null) {
          final uri = Uri.parse(_webImagePath!);
          final response = await NetworkAssetBundle(uri).load("");
          originalBytes = response.buffer.asUint8List();
        }

        // 📱 MOBILE
        else if (_image != null) {
          originalBytes = await _image!.readAsBytes();
        }

        if (originalBytes == null) throw Exception("No image bytes");

        img.Image? baseImage = img.decodeImage(originalBytes);
        if (baseImage == null) throw Exception("Error decoding image");

        final prompt = estiloFinal.toLowerCase();

        // 🎨 FILTROS SEGÚN PROMPT
        if (prompt.contains("verano")) {
          baseImage =
              img.adjustColor(baseImage, saturation: 1.3, brightness: 1.1);
        } else if (prompt.contains("invierno")) {
          baseImage =
              img.adjustColor(baseImage, saturation: 0.7, brightness: 0.9);
        } else if (prompt.contains("gala")) {
          baseImage = img.sepia(baseImage);
        }

        // 👕 SIMULACIÓN DE ROPA (SIN ASSETS)
      img.fillRect(
        baseImage,
        x1: 0,
        y1: baseImage.height - 120,
        x2: baseImage.width,
        y2: baseImage.height,
        color: img.ColorRgb8(
          prompt.contains("verano") ? 255 : 0,
          0,
          prompt.contains("invierno") ? 255 : 0,
        ),
      );

        // 🧾 CONVERTIR RESULTADO
        final resultBytes = Uint8List.fromList(img.encodePng(baseImage));

        setState(() {
          _generatedImageBytes = resultBytes;
          _isAnalyzing = false;
          _showResult = true;
        });
      } catch (e) {
        print("Error en IA local: $e");

        setState(() {
          _isAnalyzing = false;
        });

        setState(() {
      _generatedImageBytes = null; // 👈 LIMPIA RESULTADO
         });
      }
    }


// revisar 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Gris muy suave moderno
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
            // PASO 1: SUBIDA
            _buildStepHeader("1", "Sube la foto de tu mascota"),
            const SizedBox(height: 16),
            _buildImagePickerArea(),

            const SizedBox(height: 32),

            // PASO 2: ESTILO 
            _buildStepHeader("2", "Describe el corte de pelo que deseas"),
            const SizedBox(height: 16),
            _buildPromptInput(),

            const SizedBox(height: 40),

            // BOTÓN DE ACCIÓN
            _buildGenerateButton(),

            const SizedBox(height: 32),

            // RESULTADOS
            if (_isAnalyzing) _buildLoadingOverlay(),
            if (_showResult) _buildResultSection(),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // --- COMPONENTES DE INTERFAZ ---

  Widget _buildStepHeader(String number, String title) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          // CAMBIA BoxType por BoxShape AQUÍ 👇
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
                _image != null
                    ? Colors.blue.withOpacity(0.3)
                    : Colors.transparent,
            width: 2,
          ),
        ),
          child: (kIsWeb && _webImagePath != null)
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Image.network(_webImagePath!, fit: BoxFit.contain),
                )
              : (_image != null)
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Image.file(_image!, fit: BoxFit.contain,),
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

  /*Widget _buildStyleSelector() {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _estilos.length,
        itemBuilder: (context, index) {
          final estilo = _estilos[index];
          final isSelected = _selectedStyle == estilo['nombre'];
          return GestureDetector(
            onTap: () => setState(() => _selectedStyle = estilo['nombre']),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 90,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: isSelected ? estilo['color'] : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  if (isSelected)
                    BoxShadow(
                      color: estilo['color'].withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    estilo['icon'],
                    color: isSelected ? Colors.white : Colors.grey[400],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    estilo['nombre'].split(' ').last,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey[600],
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }*/

  //Para ingresar por Input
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
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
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
            _image != null
                ? const LinearGradient(
                  colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
                )
                : null,
      ),
      child: ElevatedButton.icon(
        //cambio aplicado , AGREGA VALIDACIÓN
        onPressed: ((_image != null || _webImagePath != null) &&
        !_isAnalyzing &&
        _promptController.text.isNotEmpty)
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
            "Conectando con servidores de Hugging Face",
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
              "¡Estilo Generado!",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // 👇 AQUÍ ESTÁ EL CAMBIO IMPORTANTE
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: _generatedImageBytes != null
              ? Image.memory(
                  _generatedImageBytes!,
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.contain,
                )
              : (kIsWeb && _webImagePath != null)
                  ? Image.network(
                      _webImagePath!,
                      height: 250,
                      width: double.infinity,
                      fit: BoxFit.contain,
                    )
                  : (_image != null)
                      ? Image.file(
                          _image!,
                          height: 250,
                          width: double.infinity,
                          fit: BoxFit.contain,
                        )
                      : const SizedBox(),
        ),

        const SizedBox(height: 16),

        // 👇 TEXTO ACTUALIZADO (opcional pero recomendado)
        const Text(
          "Imagen generada localmente (modo offline sin IA real)",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontStyle: FontStyle.italic,
            color: Colors.grey,
            fontSize: 13,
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
    builder: (context) => Container(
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
          padding: const EdgeInsets.all(20),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
