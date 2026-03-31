import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // 10.0.2.2 es el "localhost" para el emulador de Android
  static const String baseUrl = 'http://127.0.0.1:8000';

  /// Registra un nuevo usuario y su mascota en la base de datos PostgreSQL vía FastAPI
  static Future<Map<String, dynamic>> registrarUsuario({
    required String nombreCompleto,
    required String correo,
    required String nombreMascota,
  }) async {
    final url = Uri.parse('$baseUrl/usuarios/');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nombre_completo': nombreCompleto,
          'correo': correo,
          'nombre_mascota': nombreMascota,
        }),
      );

      // Si FastAPI responde con código 200 (Éxito)
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': '¡Registro exitoso!',
          'data': jsonDecode(
            response.body,
          ), // Devuelve los datos (incluyendo el ID generado)
        };
      } else {
        // Si hay error (Ej: El correo ya existe, que es el error 400 que programamos)
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'message': errorData['detail'] ?? 'Error desconocido en el servidor',
        };
      }
    } catch (e) {
      // Si el servidor de Python está apagado
      return {
        'success': false,
        'message': 'Error de conexión. ¿Está encendido el servidor de Python?',
      };
    }
  }

  /// Obtiene la lista de usuarios y sus mascotas desde FastAPI
  static Future<List<dynamic>> obtenerMascotas() async {
    final url = Uri.parse('$baseUrl/usuarios/');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        // Convierte el texto JSON de Python a una Lista que Flutter entiende
        return jsonDecode(response.body);
      } else {
        throw Exception('Error al cargar la base de datos');
      }
    } catch (e) {
      throw Exception('No hay conexión con el servidor Python');
    }
  }
}
