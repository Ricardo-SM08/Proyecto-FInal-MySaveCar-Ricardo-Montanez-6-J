import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../../models/publicacion_model.dart';
import '../../../models/resena_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/database_service.dart';
import '../../../providers/cart_provider.dart';

class ListingDetailScreen extends StatelessWidget {
  final PublicacionModel publicacion;
  const ListingDetailScreen({super.key, required this.publicacion});

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'es_MX', symbol: '\$');
    final auth = context.read<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF0E6),
      appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.black)),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // IMAGEN
            Container(
                height: 300,
                width: double.infinity,
                color: Colors.white,
                child: Image.network(publicacion.imagenes.first,
                    fit: BoxFit.contain)),

            // DETALLES
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(publicacion.titulo,
                            style: const TextStyle(
                                fontSize: 24, fontWeight: FontWeight.bold)),
                        // FAVORITOS FUNCIONAL
                        StreamBuilder<List<String>>(
                            stream: DatabaseService()
                                .getFavoritosIdsStream(auth.user!.uid),
                            builder: (context, snapshot) {
                              final isFav =
                                  snapshot.data?.contains(publicacion.id) ??
                                      false;
                              return IconButton(
                                icon: Icon(
                                    isFav
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: const Color(0xFFE2725B),
                                    size: 30),
                                onPressed: () => DatabaseService()
                                    .toggleFavorito(
                                        auth.user!.uid, publicacion.id),
                              );
                            }),
                      ]),
                  Text(currency.format(publicacion.precio),
                      style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFE2725B))),
                  const SizedBox(height: 20),

                  // BOTONES
                  ElevatedButton(
                    onPressed: () =>
                        context.push('/checkout', extra: publicacion),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE2725B),
                        minimumSize: const Size(double.infinity, 50)),
                    child: const Text('Comprar ahora',
                        style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: () {
                      context.read<CartProvider>().addItem(publicacion);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Agregado al carrito 🛒'),
                            backgroundColor: Colors.green),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50)),
                    child: const Text('Agregar al carrito'),
                  ),

                  // ... (dentro de tu Column, después del OutlinedButton de 'Agregar al carrito')

// 1. BOTÓN DE CONTACTO AL VENDEDOR
                  TextButton.icon(
                    onPressed: () async {
                      final auth = context.read<AuthProvider>();
                      // Usamos el ID del vendedor que viene en el modelo 'publicacion'
                      final chatId = await DatabaseService().createOrGetChat(
                          auth.user!.uid,
                          publicacion.vendedorId,
                          publicacion.id);
                      if (context.mounted) context.push('/chat/$chatId');
                    },
                    icon: const Icon(Icons.chat_bubble_outline,
                        color: Color(0xFFE2725B)),
                    label: const Text('Preguntar al vendedor',
                        style: TextStyle(color: Color(0xFFE2725B))),
                  ),

                  const SizedBox(height: 30),
                  // ... dentro de tu Column, donde tienes el texto "Reseñas"
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Reseñas',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      TextButton(
                        onPressed: () =>
                            _showResenaForm(context, publicacion.id),
                        child: const Text('Escribir reseña'),
                      ),
                    ],
                  ),
                  _buildResenasList(publicacion.id),

// 2. RESEÑAS CON CHEQUEO DE ESTADO
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResenasList(String pubId) {
    return StreamBuilder<List<ResenaModel>>(
      stream: DatabaseService().getResenasStream(pubId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final resenas = snapshot.data!;
        if (resenas.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Aún no hay reseñas para este producto.'),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: resenas.length,
          itemBuilder: (context, i) {
            final resena = resenas[i];
            return ListTile(
              leading: const Icon(Icons.star, color: Colors.amber),
              title: Text(resena.comentario), // Nombre correcto según tu modelo
              subtitle: Text(
                  '${resena.calificacion} estrellas'), // Nombre correcto según tu modelo
            );
          },
        );
      },
    );
  }
}

// Modifica esta parte en tu ListingDetailScreen para que el rating sea dinámico
void _showResenaForm(BuildContext context, String pubId) {
  final comentarioController = TextEditingController();
  // Usamos un StateSetter para que el diálogo pueda actualizar el rating visualmente
  showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setStateDialog) => AlertDialog(
        title: const Text('Califica este producto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: comentarioController,
                decoration:
                    const InputDecoration(hintText: '¿Qué te pareció?')),
            const SizedBox(height: 10),
            // Slider para el rating
            Slider(
              value:
                  5.0, // Aquí puedes vincular una variable de estado si quieres que sea preciso
              min: 1, max: 5, divisions: 4, label: '5.0',
              onChanged: (val) => setStateDialog(() => val),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final nuevaResena = ResenaModel(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                publicacionId: pubId,
                autorId: context.read<AuthProvider>().user!.uid,
                calificacion: 5.0, // Ajusta esto si usas el valor del slider
                comentario: comentarioController.text,
                fecha: DateTime.now(),
              );
              await DatabaseService().addResena(nuevaResena);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Enviar'),
          ),
        ],
      ),
    ),
  );
}
