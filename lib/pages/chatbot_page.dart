import 'package:flutter/material.dart';
import 'package:save_pets/services/gemini_service.dart'; // <-- Importación correcta

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  _ChatbotPageState createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false; // Para mostrar que el bot "está escribiendo"

  // Iniciamos con un mensaje de bienvenida para que la pantalla no esté vacía
  final List<Map<String, String>> messages = [
    {
      "type": "bot",
      "message":
          "¡Hola! 🐾 Soy la IA de Save Pets. ¿En qué te puedo ayudar hoy con tu mascota?",
    },
  ];

  void _sendMessage() async {
    String query = _controller.text.trim();
    if (query.isEmpty) return;

    _controller.clear();

    setState(() {
      messages.add({"type": "user", "message": query});
      _isTyping = true; // El bot empieza a pensar
    });

    _scrollToBottom();

    try {
      // 👇 AQUÍ ESTÁ EL CAMBIO: Ahora llamamos a GeminiService en lugar de Dialogflow
      String response = await GeminiService.getResponse(query);

      setState(() {
        messages.add({"type": "bot", "message": response});
        _isTyping = false;
      });
    } catch (e) {
      setState(() {
        messages.add({
          "type": "bot",
          "message":
              "Mmm, estoy teniendo problemas de conexión. ¿Puedes intentar de nuevo?",
        });
        _isTyping = false;
      });
    }

    _scrollToBottom();
  }

  // Truco para que la pantalla baje automáticamente al último mensaje
  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFFF1F5F9,
      ), // Un fondo gris muy claro y moderno
      appBar: AppBar(
        title: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.smart_toy, color: Color(0xFF1976D2)),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Asistente IA",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                Text(
                  _isTyping ? "Escribiendo..." : "En línea",
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1976D2), // Azul principal
        foregroundColor: Colors.white,
        elevation: 2,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Image.asset(
              'assets/images/LOGO-FUNDACION-UNIFRANZ.png',
              height: 40,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isUser = msg['type'] == 'user';

                return _buildChatBubble(msg['message']!, isUser);
              },
            ),
          ),

          // Indicador de escritura animado (sutil)
          if (_isTyping)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "El asistente está pensando...",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ),

          // Área de texto inferior
          _buildMessageInput(),
        ],
      ),
    );
  }

  // --- WIDGET PARA LAS BURBUJAS DE CHAT ---
  Widget _buildChatBubble(String message, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(
          maxWidth:
              MediaQuery.of(context).size.width *
              0.75, // Máximo 75% del ancho de la pantalla
        ),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF1976D2) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isUser ? 20 : 0),
            bottomRight: Radius.circular(isUser ? 0 : 20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          message,
          style: TextStyle(
            color: isUser ? Colors.white : const Color(0xFF1E293B),
            fontSize: 15,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  // --- WIDGET PARA LA BARRA DE ENTRADA DE TEXTO ---
  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, -2),
            blurRadius: 10,
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: "Escribe tu consulta aquí...",
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFF1976D2),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.white),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
