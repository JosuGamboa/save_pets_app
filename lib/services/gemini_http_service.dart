import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class GeminiHttpService {
  // ⚠️ PON TU API KEY AQUÍ
  static const _apiKey = 'sdfdsfsdf';

  static Future<String?> generatePetStyleImage({
    required String promptUsuario,
    required Uint8List imageBytes,
  }) async {
    try {
      final base64Image = base64Encode(imageBytes);

      // ==========================================
      // PASO 1: GEMINI ANALIZA LA FOTO Y CREA EL PROMPT
      // ==========================================

      // ✅ CORREGIDO con el nombre exacto de tu JSON
      final geminiUri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$_apiKey',
      );

      // Instrucción secreta para que Gemini actúe como creador de prompts
      final promptSecreto = """
      Actúa como un experto creador de prompts para generación de imágenes fotorrealistas.
      1. Analiza la imagen adjunta: detalla la raza del perro, color de pelaje, marcas, tamaño y postura.
      2. Aplica esta solicitud del usuario al perro: '$promptUsuario'.
      3. Escribe un prompt en INGLÉS, altamente descriptivo y fotorrealista.
      4. IMPORTANTE: Devuelve ÚNICAMENTE el prompt en inglés, sin saludos, sin explicaciones, solo el texto del prompt.
      """;

      final geminiBody = {
        "contents": [
          {
            "role": "user",
            "parts": [
              {"text": promptSecreto},
              {
                "inlineData": {"mimeType": "image/jpeg", "data": base64Image},
              },
            ],
          },
        ],
      };

      final geminiResponse = await http.post(
        geminiUri,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(geminiBody),
      );

      if (geminiResponse.statusCode != 200) {
        print("Error en Gemini Paso 1: ${geminiResponse.body}");
        return null;
      }

      final geminiData = jsonDecode(geminiResponse.body);
      final promptGenerado =
          geminiData['candidates'][0]['content']['parts'][0]['text'];
      print("Prompt maestro creado por Gemini: $promptGenerado");

      // ==========================================
      // PASO 2: IMAGEN 4 DIBUJA AL PERRO DESDE CERO
      // ==========================================

      // ✅ CORREGIDO con el nombre exacto de tu JSON
      final imagenUri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/imagen-4.0-generate-001:predict?key=$_apiKey',
      );

      final imagenBody = {
        "instances": [
          {"prompt": promptGenerado},
        ],
        "parameters": {"sampleCount": 1, "aspectRatio": "1:1"},
      };

      final imagenResponse = await http.post(
        imagenUri,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(imagenBody),
      );

      if (imagenResponse.statusCode == 200) {
        final imagenData = jsonDecode(imagenResponse.body);
        // Retornamos el Base64 de la NUEVA imagen generada
        return imagenData['predictions'][0]['bytesBase64Encoded'];
      } else {
        print("Error en Imagen Paso 2: ${imagenResponse.body}");
        return null;
      }
    } catch (e) {
      print("Excepción en el flujo de IA: $e");
      return null;
    }
  }
}
