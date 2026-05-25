import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/mensaje_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/database_service.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;
  const ChatScreen({super.key, required this.chatId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _mensajeController = TextEditingController();
  final DatabaseService _dbService = DatabaseService();

  void _enviarMensaje(String uid) {
    if (_mensajeController.text.trim().isEmpty) return;

    final nuevoMensaje = MensajeModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      remitenteId: uid, // <--- CORRECCIÓN APLICADA AQUÍ
      texto: _mensajeController.text.trim(),
      enviadoEn: DateTime.now(),
    );

    _dbService.sendMessage(widget.chatId, nuevoMensaje);
    _mensajeController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const Scaffold();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF0E6),
      appBar: AppBar(
        title: const Text('Negociación'),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<MensajeModel>>(
              stream: _dbService.getMessagesStream(widget.chatId),
              builder: (context, snapshot) {
                // <--- CORRECCIÓN: LLAVES AGREGADAS AL IF --->
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final mensajes = snapshot.data!;
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(20),
                  itemCount: mensajes.length,
                  itemBuilder: (context, i) {
                    final m = mensajes[i];
                    final esMio = m.remitenteId ==
                        user.uid; // <--- CORRECCIÓN APLICADA AQUÍ

                    return Align(
                      alignment:
                          esMio ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75),
                        decoration: BoxDecoration(
                          color: esMio
                              ? Theme.of(context).primaryColor
                              : Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft: Radius.circular(esMio ? 16 : 0),
                            bottomRight: Radius.circular(esMio ? 0 : 16),
                          ),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 5,
                                offset: const Offset(0, 2))
                          ],
                        ),
                        child: Text(
                          m.texto,
                          style: TextStyle(
                            color:
                                esMio ? Colors.white : const Color(0xFF4F4F4F),
                            fontSize: 15,
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 300.ms)
                          .slideY(begin: 0.1, end: 0),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2))
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _mensajeController,
                      style: const TextStyle(color: Color(0xFF4F4F4F)),
                      decoration: InputDecoration(
                        hintText: 'Escribe un mensaje...',
                        hintStyle: TextStyle(
                            color:
                                const Color(0xFF4F4F4F).withValues(alpha: 0.5)),
                        filled: true,
                        fillColor: const Color(0xFFFAF0E6),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  CircleAvatar(
                    backgroundColor: Theme.of(context).primaryColor,
                    child: IconButton(
                      icon:
                          const Icon(Icons.send, color: Colors.white, size: 20),
                      onPressed: () => _enviarMensaje(user.uid),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
