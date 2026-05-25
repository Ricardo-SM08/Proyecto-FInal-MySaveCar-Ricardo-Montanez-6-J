import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/chat_model.dart';
import '../../../models/usuario_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/database_service.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final dbService = DatabaseService();

    if (user == null) return const Scaffold();

    return Scaffold(
      appBar: AppBar(title: const Text('Mensajes')),
      body: StreamBuilder<List<ChatModel>>(
        stream: dbService.getUserChatsStream(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
                child: CircularProgressIndicator(
                    color: Theme.of(context).primaryColor));
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final chats = snapshot.data ?? [];

          if (chats.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_bubble_outline,
                          size: 80,
                          color: const Color(0xFFD2B48C).withValues(alpha: 0.5))
                      .animate()
                      .scale(),
                  const SizedBox(height: 16),
                  const Text(
                    'No tienes conversaciones activas.\n¡Empieza a negociar!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Color(0xFF4F4F4F),
                        fontSize: 16,
                        fontWeight: FontWeight.w500),
                  ).animate().fadeIn(delay: 200.ms),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: chats.length,
            itemBuilder: (context, i) {
              final chat = chats[i];

              final otroUsuarioId = chat.participantes.firstWhere(
                  (id) => id != user.uid,
                  orElse: () => 'Desconocido');

              return FutureBuilder<UsuarioModel?>(
                future: dbService.getUser(otroUsuarioId),
                builder: (context, userSnapshot) {
                  String nombreDestinatario = 'Cargando...';

                  if (userSnapshot.connectionState == ConnectionState.done) {
                    nombreDestinatario =
                        userSnapshot.data?.nombre ?? 'Usuario Desconocido';
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    color: Colors.white,
                    elevation: 2,
                    shadowColor: Colors.black.withValues(alpha: 0.05),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide.none,
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      leading: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .primaryColor
                              .withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.person,
                            color: Theme.of(context).primaryColor),
                      ),
                      title: Text(nombreDestinatario,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF4F4F4F))),
                      subtitle: Text(
                        chat.ultimoMensaje,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios,
                          size: 16, color: Colors.grey),
                      onTap: () => context.push('/chat/${chat.id}'),
                    ),
                  ).animate().fadeIn(delay: (100 * i).ms).slideX(begin: 0.1);
                },
              );
            },
          );
        },
      ),
    );
  }
}
