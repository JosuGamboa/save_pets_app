import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class GeminiHttpService {
  // ⚠️ PON TU API KEY AQUÍ
  static const _apiKey = '';

  // =========================================================================
  // FUNCIÓN 1: PARA scanner_page.dart (Cortes de pelo)
  // Restricción: Solo PERROS
  // =========================================================================
  static Future<String?> generatePetStyleImage({
    required String promptUsuario,
    required Uint8List imageBytes,
  }) async {
    try {
      final base64Image = base64Encode(imageBytes);

      // --- 🔥 PASO 0: CLASIFICADOR PUENTE (Validación de Perro) ---
      // CORRECCIÓN: Usamos gemini-2.5-flash que es el que funciona en tu cuenta
      final classifierUri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$_apiKey',
      );

      final classificationPrompt = """
      Actúa como un clasificador visual estricto. Analiza la imagen adjunta.
      Determina qué animal es el sujeto principal.
      Responde ÚNICAMENTE con una palabra en minúsculas de esta lista: 'perro', 'otro'.
      Responde 'otro' si no es un perro, si hay múltiples especies, o si no está claro.
      No des explicaciones. Solo la palabra.
      """;

      final classifierBody = {
        "contents": [
          {
            "role": "user",
            "parts": [
              {"text": classificationPrompt},
              {
                "inlineData": {"mimeType": "image/jpeg", "data": base64Image},
              },
            ],
          },
        ],
      };

      final classifierResponse = await http.post(
        classifierUri,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(classifierBody),
      );

      if (classifierResponse.statusCode != 200) {
        print("Error en el clasificador: ${classifierResponse.body}");
        return null;
      }

      final classifierData = jsonDecode(classifierResponse.body);
      final animalIdentificado =
          classifierData['candidates'][0]['content']['parts'][0]['text']
              .toString()
              .trim()
              .toLowerCase();

      print("Clasificador Identificó: '$animalIdentificado'");

      // CORRECCIÓN: Usamos .contains() por si la IA le pone un punto final (ej: "perro.")
      if (!animalIdentificado.contains('perro')) {
        print(
          "VALIDACIÓN FALLIDA: Esta función solo acepta imágenes de perros.",
        );
        return null;
      }

      // --- FIN DEL PASO 0 (Si llega aquí, es un perro confirmado) ---

      final geminiUri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$_apiKey',
      );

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

      if (geminiResponse.statusCode != 200) return null;

      final geminiData = jsonDecode(geminiResponse.body);
      final promptGenerado =
          geminiData['candidates'][0]['content']['parts'][0]['text'];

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
        return imagenData['predictions'][0]['bytesBase64Encoded'];
      }
      return null;
    } catch (e) {
      print("Excepción en generatePetStyleImage: $e");
      return null;
    }
  }

  // =========================================================================
  // FUNCIÓN 2: PARA service_detail_page.dart (Probador Virtual - Fidelidad Alta)
  // Restricción: Solo PERROS o GATOS
  // =========================================================================
  static Future<String?> generateVirtualTryOn({
    required String nombreProducto,
    required Uint8List petImageBytes,
    required Uint8List prendaImageBytes,
    required String prendaExtension,
  }) async {
    try {
      final base64Pet = base64Encode(petImageBytes);
      final base64Prenda = base64Encode(prendaImageBytes);
      final mimePrenda =
          prendaExtension == 'jpg' ? 'image/jpeg' : 'image/$prendaExtension';

      // --- 🔥 PASO 0: CLASIFICADOR PUENTE (Validación de Perro o Gato) ---
      final classifierUri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$_apiKey',
      );

      final classificationPrompt = """
      Actúa como un clasificador visual estricto. Analiza la imagen adjunta.
      Determina qué animal es el sujeto principal.
      Responde ÚNICAMENTE con una palabra en minúsculas de esta lista: 'perro', 'gato', 'otro'.
      Responde 'otro' si no es perro ni gato, si hay múltiples especies, o si no está claro.
      No des explicaciones. Solo la palabra.
      """;

      final classifierBody = {
        "contents": [
          {
            "role": "user",
            "parts": [
              {"text": classificationPrompt},
              {
                "inlineData": {"mimeType": "image/jpeg", "data": base64Pet},
              },
            ],
          },
        ],
      };

      final classifierResponse = await http.post(
        classifierUri,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(classifierBody),
      );

      if (classifierResponse.statusCode != 200) {
        print("Error en el clasificador: ${classifierResponse.body}");
        return null;
      }

      final classifierData = jsonDecode(classifierResponse.body);
      final animalIdentificado =
          classifierData['candidates'][0]['content']['parts'][0]['text']
              .toString()
              .trim()
              .toLowerCase();

      print("Clasificador Identificó Mascota como: '$animalIdentificado'");

      // CORRECCIÓN: Usamos .contains()
      if (!animalIdentificado.contains('perro') &&
          !animalIdentificado.contains('gato')) {
        print("VALIDACIÓN FALLIDA: Esta función solo acepta perros o gatos.");
        return null;
      }

      // --- FIN DEL PASO 0 ---

      final geminiUri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$_apiKey',
      );

      final promptSecreto = """
      You are an expert prompt engineer for strict image-to-image translation.
      Image 1 is the subject (a pet).
      Image 2 is the exact garment to apply ($nombreProducto).
      
      TASK:
      Write an English prompt for an image generator to recreate Image 1 EXACTLY.
      CRITICAL INSTRUCTIONS:
      - 100% same background and environment.
      - 100% same dog identity, breed, fur color, and facial expression.
      - 100% same pose and lighting.
      - The ONLY difference must be that the dog is now wearing the exact garment from Image 2 (match the texture and exact color).
      Return ONLY the English prompt. No markdown, no greetings.
      """;

      final geminiBody = {
        "contents": [
          {
            "role": "user",
            "parts": [
              {"text": promptSecreto},
              {
                "inlineData": {"mimeType": "image/jpeg", "data": base64Pet},
              },
              {
                "inlineData": {"mimeType": mimePrenda, "data": base64Prenda},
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
      print("Prompt estricto creado por Gemini: $promptGenerado");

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
