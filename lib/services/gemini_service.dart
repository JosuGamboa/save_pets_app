import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static const String _apiKey = 'AIzaSyDcrOibNlqg8GEfKmMmcbT-AY5IKPPmZ8A';

  static Future<String> getResponse(String promptUsuario) async {
    // 1. Usamos la generación actual (2026) de Google
    final model = GenerativeModel(
      model: 'gemini-2.5-flash', // <-- ¡EL CAMBIO MÁGICO!
      apiKey: _apiKey,
    );

    // 2. INYECCIÓN DE PERSONALIDAD (El truco maestro)
    // Engañamos a la IA combinando sus reglas con la pregunta real del usuario
    final promptCompleto = """
    Eres el asistente virtual experto de la aplicación Save Pets, enfocada en el bienestar de perros y gatos en Cochabamba, Bolivia. 
    Conoces sobre salud preventiva, nutrición animal y la Ley 700 de Bolivia contra el maltrato animal. 
    Tus respuestas deben ser amables, empáticas, cortas (no más de 3 párrafos) y muy fáciles de entender. 
    Siempre aclara que, en caso de emergencia médica, el dueño debe acudir a una veterinaria real.
    
    Por favor, responde a la siguiente interacción del usuario:
    "$promptUsuario"
    """;

    // 3. BUCLE DE AUTO-REINTENTO
    for (int intento = 1; intento <= 3; intento++) {
      try {
        final response = await model.generateContent([
          Content.text(promptCompleto),
        ]);
        return response.text ??
            "Mmm, me quedé sin palabras. ¿Puedes preguntar de otra forma?";
      } catch (e) {
        String errorText = e.toString();
        print("🔴 ALERTA ROJA (Intento $intento) - Error real: $errorText");

        if ((errorText.contains('503') || errorText.contains('high demand')) &&
            intento < 3) {
          await Future.delayed(const Duration(seconds: 2));
          continue;
        }

        if (errorText.contains('503') || errorText.contains('high demand')) {
          return "¡Uf! 🐾 Hay muchísimos dueños preguntando al mismo tiempo. Dame un minutito para tomar agua y vuelve a intentar.";
        }

        return "Hubo un cortocircuito 🔌 Detalle: ${errorText.substring(0, errorText.length > 40 ? 40 : errorText.length)}...";
      }
    }
    return "Error desconocido.";
  }
}
