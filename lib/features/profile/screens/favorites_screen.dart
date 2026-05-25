import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/publicacion_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/database_service.dart';
import '../../home/widgets/listing_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final dbService = DatabaseService();

    if (user == null) return const Scaffold();

    return Scaffold(
      appBar: AppBar(title: const Text('Mis Favoritos')),
      body: StreamBuilder<List<String>>(
        stream: dbService.getFavoritosIdsStream(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
                child: CircularProgressIndicator(
                    color: Theme.of(context).primaryColor));
          }

          final favoritosIds = snapshot.data ?? [];

          if (favoritosIds.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border,
                          size: 80,
                          color: Theme.of(context)
                              .primaryColor
                              .withValues(alpha: 0.3))
                      .animate()
                      .scale(),
                  const SizedBox(height: 16),
                  const Text(
                    'No tienes favoritos aún.\n¡Explora y guarda lo que te guste!',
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

          return GridView.builder(
            padding: const EdgeInsets.all(20),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.78,
            ),
            itemCount: favoritosIds.length,
            itemBuilder: (context, index) {
              final publicacionId = favoritosIds[index];

              return FutureBuilder<PublicacionModel?>(
                future: dbService.getPublicacionById(publicacionId),
                builder: (context, pubSnapshot) {
                  if (pubSnapshot.connectionState == ConnectionState.waiting) {
                    return Container(
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16)),
                      child: Center(
                          child: CircularProgressIndicator(
                              color: Theme.of(context).primaryColor)),
                    );
                  }

                  final pub = pubSnapshot.data;
                  if (pub == null) {
                    return const SizedBox.shrink();
                  }

                  return ListingCard(
                    publicacion: pub,
                    onTap: () => context.push('/listing-detail', extra: pub),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
