import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_animate/flutter_animate.dart';

class FavoriteButton extends StatelessWidget {
  final String userId;
  final String publicacionId;

  const FavoriteButton({
    super.key,
    required this.userId,
    required this.publicacionId,
  });

  @override
  Widget build(BuildContext context) {
    // Referencia directa al documento de este artículo dentro de los favoritos del usuario
    final docRef = FirebaseFirestore.instance
        .collection('usuarios')
        .doc(userId)
        .collection('favoritos')
        .doc(publicacionId);

    return StreamBuilder<DocumentSnapshot>(
      stream: docRef.snapshots(),
      builder: (context, snapshot) {
        // Si el snapshot tiene datos y el documento existe, significa que es favorito
        final bool isFavorite = snapshot.hasData && snapshot.data!.exists;

        return IconButton(
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite
                ? const Color(0xFF00E5FF)
                : Colors.white, // Cian Neón si es favorito
            size: 28,
          ),
          onPressed: () async {
            try {
              if (isFavorite) {
                // Si ya era favorito, lo removemos de la nube
                await docRef.delete();
              } else {
                // Si no, lo registramos con la fecha de guardado
                await docRef.set({
                  'agregado_en': DateTime.now().toIso8601String(),
                });
              }
            } catch (e) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error al actualizar favoritos: $e')),
              );
            }
          },
        )
            // Aplicamos un efecto de rebote elástico cada vez que cambia el estado (isFavorite)
            .animate(target: isFavorite ? 1 : 0)
            .scale(
                duration: 250.ms,
                curve: Curves.easeOutBack,
                begin: const Offset(0.8, 0.8),
                end: const Offset(1.1, 1.1));
      },
    );
  }
}
