import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/publicacion_model.dart';

class ListingCard extends StatelessWidget {
  final PublicacionModel publicacion;
  final VoidCallback onTap;

  const ListingCard(
      {super.key, required this.publicacion, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final currencyFormatter =
        NumberFormat.currency(locale: 'es_MX', symbol: '\$');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // <--- CORRECCIÓN DE IMAGEN --->
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: Container(
                  width: double.infinity,
                  color: Colors
                      .white, // Fondo blanco para que las piezas luzcan limpias
                  child: Hero(
                    tag: 'image_${publicacion.id}',
                    child: publicacion.imagenes.isNotEmpty
                        ? Image.network(
                            publicacion.imagenes.first,
                            fit: BoxFit
                                .contain, // <--- CAMBIO CLAVE PARA NO RECORTAR
                            errorBuilder: (ctx, err, stack) => const Icon(
                                Icons.broken_image,
                                color: Colors.grey,
                                size: 50),
                          )
                        : const Icon(Icons.directions_car,
                            color: Colors.grey, size: 50),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    publicacion.titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF1E293B)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    publicacion.tipo.toUpperCase(),
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                        letterSpacing: 1),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currencyFormatter.format(publicacion.precio),
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
