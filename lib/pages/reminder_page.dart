import 'package:flutter/material.dart';

class ReminderPage extends StatefulWidget {
  const ReminderPage({super.key});

  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
  // 📝 Base de datos simulada de Recordatorios (Pre-poblada para la demo)
  final List<Map<String, dynamic>> _reminders = [
    {
      'id': 1,
      'title': 'Vacuna Quíntuple - Max',
      'description': 'Refuerzo anual en la Clínica Peluditos.',
      'dateTime': DateTime.now().add(const Duration(days: 2, hours: 4)),
      'type': 'Salud',
      'icon': Icons.vaccines_rounded,
      'color': Colors.redAccent,
      'isCompleted': false,
    },
    {
      'id': 2,
      'title': 'Baño y Corte - Pelusa',
      'description': 'Cita en la estética canina "Huellitas".',
      'dateTime': DateTime.now().add(const Duration(days: 5, hours: 2)),
      'type': 'Estética',
      'icon': Icons.content_cut_rounded,
      'color': Colors.purple,
      'isCompleted': false,
    },
    {
      'id': 3,
      'title': 'Comprar Croquetas',
      'description': 'Bolsa de 15kg de alimento para cachorro.',
      'dateTime': DateTime.now().add(const Duration(days: 12, hours: 6)),
      'type': 'Alimentación',
      'icon': Icons.shopping_basket_rounded,
      'color': Colors.orange,
      'isCompleted': false,
    },
  ];

  // --- FUNCIÓN PARA MARCAR COMO COMPLETADO ---
  void _toggleCompletion(int index) {
    setState(() {
      _reminders[index]['isCompleted'] = !_reminders[index]['isCompleted'];
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _reminders[index]['isCompleted']
              ? '¡Recordatorio completado! Buen trabajo 🎉'
              : 'Recordatorio reactivado',
        ),
        backgroundColor:
            _reminders[index]['isCompleted'] ? Colors.green : Colors.grey[800],
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // --- FUNCIÓN PARA ABRIR EL CREADOR DE RECORDATORIOS (BOTTOM SHEET) ---
  void _abrirCreadorRecordatorio() {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    DateTime? selectedDateTime;
    String selectedType = 'Salud'; // Valor por defecto

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Para que el teclado no tape el formulario
      backgroundColor: Colors.transparent,
      builder: (context) {
        // StatefulBuilder nos permite actualizar la fecha dentro del modal
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              padding: EdgeInsets.only(
                bottom:
                    MediaQuery.of(
                      context,
                    ).viewInsets.bottom, // Ajuste para teclado
                top: 24,
                left: 24,
                right: 24,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 50,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Row(
                      children: [
                        Icon(
                          Icons.add_alert_rounded,
                          color: Color(0xFF1976D2),
                          size: 28,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Nuevo Recordatorio',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // CAMPO: TÍTULO
                    TextField(
                      controller: titleController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: '¿Qué necesitas recordar?',
                        prefixIcon: const Icon(Icons.edit_note_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // CAMPO: DESCRIPCIÓN
                    TextField(
                      controller: descriptionController,
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'Detalles (Opcional)',
                        prefixIcon: const Icon(Icons.subject_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // SELECTOR DE FECHA Y HORA
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.calendar_month_rounded,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Fecha y Hora',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  selectedDateTime == null
                                      ? 'No seleccionada'
                                      : _formatearFechaHora(selectedDateTime!),
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime.now(),
                                lastDate: DateTime(2100),
                              );
                              if (date != null) {
                                final time = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay.now(),
                                );
                                if (time != null) {
                                  setModalState(() {
                                    selectedDateTime = DateTime(
                                      date.year,
                                      date.month,
                                      date.day,
                                      time.hour,
                                      time.minute,
                                    );
                                  });
                                }
                              }
                            },
                            child: const Text('Elegir'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // BOTÓN GUARDAR
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1976D2),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          if (titleController.text.isEmpty ||
                              selectedDateTime == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Por favor, ingresa un título y una fecha 🐾',
                                ),
                                backgroundColor: Colors.orange,
                              ),
                            );
                            return;
                          }
                          // Añadir a la lista principal
                          setState(() {
                            _reminders.add({
                              'id': DateTime.now().millisecondsSinceEpoch,
                              'title': titleController.text,
                              'description': descriptionController.text,
                              'dateTime': selectedDateTime,
                              'type': selectedType,
                              'icon': Icons.event_available_rounded,
                              'color': Colors.blue,
                              'isCompleted': false,
                            });
                            // Ordenar la lista por fecha
                            _reminders.sort(
                              (a, b) => (a['dateTime'] as DateTime).compareTo(
                                b['dateTime'] as DateTime,
                              ),
                            );
                          });
                          Navigator.pop(context); // Cerrar modal
                        },
                        child: const Text(
                          'Guardar Recordatorio',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- AYUDANTES DE TEXTO ---
  String _formatearFechaHora(DateTime dt) {
    List<String> meses = [
      'Ene',
      'Feb',
      'Mar',
      'Abr',
      'May',
      'Jun',
      'Jul',
      'Ago',
      'Sep',
      'Oct',
      'Nov',
      'Dic',
    ];
    String minuto = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${meses[dt.month - 1]} ${dt.year} - ${dt.hour}:$minuto';
  }

  String _obtenerDia(DateTime dt) => dt.day.toString().padLeft(2, '0');
  String _obtenerMes(DateTime dt) {
    List<String> meses = [
      'ENE',
      'FEB',
      'MAR',
      'ABR',
      'MAY',
      'JUN',
      'JUL',
      'AGO',
      'SEP',
      'OCT',
      'NOV',
      'DIC',
    ];
    return meses[dt.month - 1];
  }

  @override
  Widget build(BuildContext context) {
    // Separar completados y pendientes
    final pendientes = _reminders.where((r) => !r['isCompleted']).toList();
    final completados = _reminders.where((r) => r['isCompleted']).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        shadowColor: Colors.black12,
        title: const Text(
          'Agenda y Recordatorios',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Image.asset(
              'assets/images/LOGO-FUNDACION-UNIFRANZ.png',
              height: 35,
            ),
          ),
        ],
      ),

      // BOTÓN FLOTANTE PRINCIPAL
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirCreadorRecordatorio,
        backgroundColor: const Color(0xFF1E293B), // Azul Oscuro Premium
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Nuevo',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TARJETA DE RESUMEN
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1976D2), Color(0xFF0D47A1)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withAlpha(50),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Resumen Semanal',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    pendientes.isEmpty
                        ? '¡Todo al día! 🐾'
                        : 'Tienes ${pendientes.length} tareas pendientes',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // LISTA DE PENDIENTES
            const Text(
              'Próximos Eventos',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 16),

            if (pendientes.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_available_rounded,
                        size: 64,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No hay eventos próximos',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...pendientes.map((rem) => _buildReminderCard(rem)).toList(),

            // LISTA DE COMPLETADOS (Opcional, se muestra si hay alguno)
            if (completados.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Completados',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 16),
              ...completados
                  .map((rem) => _buildReminderCard(rem, isCompletedUI: true))
                  .toList(),
            ],

            const SizedBox(
              height: 80,
            ), // Espacio para que el Floating Button no tape el último item
          ],
        ),
      ),
    );
  }

  // --- WIDGET PARA LA TARJETA DEL RECORDATORIO ---
  Widget _buildReminderCard(
    Map<String, dynamic> reminder, {
    bool isCompletedUI = false,
  }) {
    DateTime dt = reminder['dateTime'];
    Color themeColor = isCompletedUI ? Colors.grey : reminder['color'];

    // Buscar el índice real en la lista principal para la función toggle
    int realIndex = _reminders.indexWhere(
      (element) => element['id'] == reminder['id'],
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // FRANJA DE COLOR IZQUIERDA
              Container(width: 6, color: themeColor),

              // SECCIÓN DE FECHA (CALENDARIO)
              Container(
                width: 80,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: themeColor.withAlpha(isCompletedUI ? 20 : 15),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _obtenerMes(dt),
                      style: TextStyle(
                        color: themeColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      _obtenerDia(dt),
                      style: TextStyle(
                        color: themeColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 26,
                      ),
                    ),
                  ],
                ),
              ),

              // SECCIÓN DE DETALLES
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Icon(
                            reminder['icon'],
                            size: 16,
                            color:
                                isCompletedUI ? Colors.grey : Colors.grey[700],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            reminder['type'],
                            style: TextStyle(
                              color:
                                  isCompletedUI
                                      ? Colors.grey
                                      : Colors.grey[700],
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        reminder['title'],
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: isCompletedUI ? Colors.grey : Colors.black87,
                          decoration:
                              isCompletedUI ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (reminder['description'].toString().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          reminder['description'],
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 14,
                            color: Colors.blueGrey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}',
                            style: const TextStyle(
                              color: Colors.blueGrey,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // BOTÓN CHECKBOX
              IconButton(
                icon: Icon(
                  isCompletedUI
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: isCompletedUI ? Colors.green : Colors.grey[400],
                  size: 28,
                ),
                onPressed: () => _toggleCompletion(realIndex),
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}
