import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:postgres/postgres.dart'; // 👈 paquete para conexión directa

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

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': '¡Registro exitoso!',
          'data': jsonDecode(response.body),
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'message': errorData['detail'] ?? 'Error desconocido en el servidor',
        };
      }
    } catch (e) {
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
        return jsonDecode(response.body);
      } else {
        throw Exception('Error al cargar la base de datos');
      }
    } catch (e) {
      throw Exception('No hay conexión con el servidor Python');
    }
  }

  /// Nuevo: Registro de usuario (solo datos de login)
  static Future<Map<String, dynamic>> registerUser({
    required String nombreCompleto,
    required String correo,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/register');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nombre_completo': nombreCompleto,
          'correo': correo,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Usuario registrado correctamente',
          'data': jsonDecode(response.body),
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'message': errorData['detail'] ?? 'Error en registro',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión al servidor',
      };
    }
  }

  /// Nuevo: Login de usuario
  static Future<Map<String, dynamic>> loginUser({
    required String correo,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/login');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'correo': correo,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'nombre': data['nombre_completo'],
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'message': errorData['detail'] ?? 'Credenciales inválidas',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión al servidor',
      };
    }
  }
}

/// 👇 NUEVO: Conexión directa a PostgreSQL para pruebas locales
class DBService {
  static late PostgreSQLConnection connection;

  /// Conectar a tu base de datos local
  static Future<void> connect() async {
    connection = PostgreSQLConnection(
      "localhost", // host
      5432,        // puerto
      "savepets_db", // nombre de tu base
      username: "postgres",
      password: "root", // 👈 tu contraseña
    );
    await connection.open();
    print("✅ Conectado a PostgreSQL directamente");
  }

  /// Login directo sin backend
  static Future<Map<String, dynamic>> login(String correo, String password) async {
    final results = await connection.query(
      "SELECT nombre_completo FROM usuarios WHERE correo=@correo AND password=@password",
      substitutionValues: {
        "correo": correo,
        "password": password,
      },
    );

    if (results.isNotEmpty) {
      return {"success": true, "nombre": results.first[0]};
    }
    return {"success": false, "message": "Credenciales inválidas"};
  }

  /// Registro directo sin backend
  static Future<Map<String, dynamic>> register(String nombre, String correo, String password) async {
    await connection.query(
      "INSERT INTO usuarios (nombre_completo, correo, password) VALUES (@nombre, @correo, @password)",
      substitutionValues: {
        "nombre": nombre,
        "correo": correo,
        "password": password,
      },
    );
    return {"success": true, "message": "Usuario registrado"};
  }
}
