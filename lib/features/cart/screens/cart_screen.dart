import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart'; // <-- IMPORTANTE: Agregado para poder usar context.go()
import '../../../providers/cart_provider.dart';
import '../../../providers/auth_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final auth = context.watch<AuthProvider>();
    final currencyFormatter =
        NumberFormat.currency(locale: 'es_MX', symbol: '\$');

    return Scaffold(
      appBar: AppBar(title: const Text('Tu Carrito')),
      body: cart.items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined,
                          size: 80,
                          color: const Color(0xFFD2B48C).withValues(alpha: 0.5))
                      .animate()
                      .scale(),
                  const SizedBox(height: 16),
                  const Text('Tu carrito está vacío',
                      style: TextStyle(
                          fontSize: 20,
                          color: Color(0xFF4F4F4F),
                          fontWeight: FontWeight.bold)),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      final item = cart.items.values.toList()[index];
                      final productId = cart.items.keys.toList()[index];

                      return Card(
                        color: Colors.white,
                        elevation: 2,
                        shadowColor: Colors.black.withValues(alpha: 0.05),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide.none,
                        ),
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: item.publicacion.imagenes.isNotEmpty
                                ? Image.network(item.publicacion.imagenes.first,
                                    width: 60, height: 60, fit: BoxFit.cover)
                                : Container(
                                    width: 60,
                                    height: 60,
                                    color: const Color(0xFFFFF8DC),
                                    child: const Icon(Icons.car_crash,
                                        color: Color(0xFFD2B48C))),
                          ),
                          title: Text(item.publicacion.titulo,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF4F4F4F))),
                          subtitle: Text(
                            currencyFormatter.format(item.publicacion.precio),
                            style: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.bold),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline,
                                    color: Color(0xFF4F4F4F)),
                                onPressed: () => cart.decrementItem(productId),
                              ),
                              Text('${item.cantidad}',
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF4F4F4F))),
                              IconButton(
                                icon: Icon(Icons.add_circle_outline,
                                    color: Theme.of(context).primaryColor),
                                onPressed: () => cart.addItem(item.publicacion),
                              ),
                            ],
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(delay: (100 * index).ms)
                          .slideX(begin: -0.1);
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 20,
                          offset: const Offset(0, -5))
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total a pagar:',
                              style: TextStyle(
                                  fontSize: 18, color: Color(0xFF4F4F4F))),
                          Text(
                            currencyFormatter.format(cart.totalAmount),
                            style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF4F4F4F)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: cart.isProcessing
                            ? null
                            : () {
                                if (auth.user == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content:
                                            Text('Inicia sesión para comprar')),
                                  );
                                  return;
                                }
                                // ABRIMOS EL FORMULARIO DE CHECKOUT
                                _mostrarFormularioCheckout(
                                    context, cart, auth.user!.uid);
                              },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          backgroundColor: const Color(
                              0xFFE2725B), // Color corporativo Terracota
                        ),
                        child: cart.isProcessing
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : const Text('Confirmar Compra',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  // --- LÓGICA DEL FORMULARIO DE ENVÍO Y PAGO ---
  void _mostrarFormularioCheckout(
      BuildContext context, CartProvider cart, String userId) {
    final direccionController = TextEditingController();
    final pagoController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bottomSheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(bottomSheetContext).viewInsets.bottom,
          top: 24,
          left: 24,
          right: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Datos de Envío',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: direccionController,
              decoration: const InputDecoration(
                labelText: 'Dirección completa (Ej. Av. Juárez #123)',
                prefixIcon: Icon(Icons.location_on_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: pagoController,
              decoration: const InputDecoration(
                labelText: 'Método de pago (Ej. Tarjeta terminada en 4567)',
                prefixIcon: Icon(Icons.credit_card),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE2725B),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () async {
                  if (direccionController.text.isEmpty ||
                      pagoController.text.isEmpty) {
                    ScaffoldMessenger.of(bottomSheetContext).showSnackBar(
                        const SnackBar(
                            content: Text('Por favor llena todos los campos')));
                    return;
                  }

                  final direccion = direccionController.text.trim();
                  final pago = pagoController.text.trim();

                  // Cerramos el BottomSheet antes de procesar el pago
                  Navigator.pop(bottomSheetContext);

                  try {
                    // LLamamos a la función con los 3 argumentos requeridos
                    await cart.checkout(userId, direccion, pago);

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('¡Compra realizada con éxito!'),
                        backgroundColor: Colors.green,
                      ));
                      context.go('/home'); // Navegamos al inicio
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('Error: $e'),
                          backgroundColor: Colors.red));
                    }
                  }
                },
                child: const Text('Confirmar Pedido',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
