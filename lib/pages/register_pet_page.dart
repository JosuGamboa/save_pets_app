import 'package:flutter/material.dart';
import '../services/api_service.dart'; // Importamos tu servicio API

class RegisterPetPage extends StatefulWidget {
  const RegisterPetPage({super.key});

  @override
  State<RegisterPetPage> createState() => _RegisterPetPageState();
}

class _RegisterPetPageState extends State<RegisterPetPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false; // Para mostrar un circulito de carga

  // Datos del dueño (NUEVOS, requeridos por el backend)
  String nombreDueno = '';
  String correoDueno = '';

  // Datos de la mascota
  String nombreMascota = '';
  String especie = 'Perro';
  String raza = '';
  String edad = '';
  String sexo = 'Macho';
  bool vacunado = false;
  bool esterilizado = false;
  DateTime? fechaVacunacion;

  Future<void> _selectFechaVacunacion(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2010),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        fechaVacunacion = picked;
      });
    }
  }

  Future<void> _guardarMascota() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      setState(() => _isLoading = true); // Encendemos la carga

      // LLAMAMOS AL SERVICIO QUE CREAMOS ANTES
      final response = await ApiService.registrarUsuario(
        nombreCompleto: nombreDueno,
        correo: correoDueno,
        nombreMascota: nombreMascota,
      );

      setState(() => _isLoading = false); // Apagamos la carga

      if (response['success'] == true) {
        showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('🐶 Registro Exitoso'),
                content: Text(
                  'Mascota "$nombreMascota" registrada. Revisa el correo "$correoDueno" para más detalles.',
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context); // Cierra el diálogo
                      Navigator.pop(context); // Regresa al inicio
                    },
                    child: const Text(
                      'OK',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
        );
      } else {
        _mostrarError(response['message'] ?? 'Error desconocido');
      }
    }
  }

  void _mostrarError(String mensaje) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('⚠️ Error'),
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Registrar Mascota',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- SECCIÓN DUEÑO ---
              const Text(
                'Datos del Dueño',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1976D2),
                ),
              ),
              const SizedBox(height: 10),

              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Tu Nombre Completo',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator:
                    (value) => value!.isEmpty ? 'Ingresa tu nombre' : null,
                onSaved: (value) => nombreDueno = value!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Tu Correo Electrónico',
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                keyboardType: TextInputType.emailAddress,
                validator:
                    (value) =>
                        value!.isEmpty || !value.contains('@')
                            ? 'Ingresa un correo válido'
                            : null,
                onSaved: (value) => correoDueno = value!,
              ),

              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 10),

              // --- SECCIÓN MASCOTA ---
              const Text(
                'Datos de la Mascota',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1976D2),
                ),
              ),
              const SizedBox(height: 10),

              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Nombre de la mascota',
                  prefixIcon: const Icon(Icons.pets),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator:
                    (value) =>
                        value!.isEmpty ? 'Este campo es obligatorio' : null,
                onSaved: (value) => nombreMascota = value!,
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: 'Especie',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      value: especie,
                      items: const [
                        DropdownMenuItem(value: 'Perro', child: Text('Perro')),
                        DropdownMenuItem(value: 'Gato', child: Text('Gato')),
                      ],
                      onChanged: (value) => setState(() => especie = value!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: 'Sexo',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      value: sexo,
                      items: const [
                        DropdownMenuItem(value: 'Macho', child: Text('Macho')),
                        DropdownMenuItem(
                          value: 'Hembra',
                          child: Text('Hembra'),
                        ),
                      ],
                      onChanged: (value) => setState(() => sexo = value!),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Raza (Opcional)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      onSaved: (value) => raza = value ?? '',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Edad',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      keyboardType: TextInputType.number,
                      onSaved: (value) => edad = value ?? '0',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  children: [
                    CheckboxListTile(
                      title: const Text('¿Está vacunado?'),
                      activeColor: const Color(0xFF1976D2),
                      value: vacunado,
                      onChanged: (value) {
                        setState(() {
                          vacunado = value!;
                          if (!vacunado) fechaVacunacion = null;
                        });
                      },
                    ),
                    if (vacunado)
                      ListTile(
                        title: const Text(
                          'Fecha de vacunación',
                          style: TextStyle(fontSize: 14),
                        ),
                        subtitle: Text(
                          fechaVacunacion != null
                              ? fechaVacunacion!.toLocal().toString().split(
                                ' ',
                              )[0]
                              : 'Toca para seleccionar',
                          style: TextStyle(
                            color:
                                fechaVacunacion != null
                                    ? Colors.black
                                    : Colors.red,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.calendar_today,
                          color: Color(0xFF1976D2),
                        ),
                        onTap: () => _selectFechaVacunacion(context),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: CheckboxListTile(
                  title: const Text('¿Está esterilizado?'),
                  activeColor: const Color(0xFF1976D2),
                  value: esterilizado,
                  onChanged: (value) => setState(() => esterilizado = value!),
                ),
              ),

              const SizedBox(height: 30),

              // BOTÓN DE GUARDAR
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _guardarMascota,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1976D2),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child:
                      _isLoading
                          ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                          : const Text(
                            'Guardar Mascota',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
