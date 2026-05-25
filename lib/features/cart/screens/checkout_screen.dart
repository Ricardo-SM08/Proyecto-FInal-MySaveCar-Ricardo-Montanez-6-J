import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../../models/publicacion_model.dart';
import '../../../models/orden_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/database_service.dart';

class CheckoutScreen extends StatefulWidget {
  final PublicacionModel publicacion;
  const CheckoutScreen({super.key, required this.publicacion});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  // Variables de estado que guardan los datos editables
  String _direccion = '';
  String _metodoPago = '';
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'es_MX', symbol: '\$');
    final fechaEntrega = DateTime.now().add(const Duration(days: 3));
    final fechaFormateada = DateFormat('dd MMM', 'es_MX').format(fechaEntrega);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Color gris claro tipo ML
      appBar: AppBar(
        title: const Text('Confirmar compra',
            style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFFE2725B),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 1. DIRECCIÓN DE ENVÍO
            _buildSectionCard(
              title: 'Enviar a:',
              content: _direccion,
              icon: Icons.location_on_outlined,
              onEdit: () =>
                  _editarCampo('Dirección de envío', _direccion, true),
            ),

            // 2. MÉTODO DE PAGO
            _buildSectionCard(
              title: 'Pago:',
              content: _metodoPago,
              icon: Icons.credit_card,
              onEdit: () => _editarCampo('Método de pago', _metodoPago, false),
            ),

            // 3. FECHA DE LLEGADA
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(8)),
              child: Row(
                children: [
                  const Icon(Icons.local_shipping, color: Colors.green),
                  const SizedBox(width: 10),
                  Text('Llega entre el $fechaFormateada',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.green)),
                ],
              ),
            ),

            // 4. RESUMEN DE PRECIO
            _buildPriceSummary(currency),

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isProcessing
                  ? null
                  : () => _procesarCompra(context, fechaEntrega),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE2725B),
                  minimumSize: const Size(double.infinity, 50)),
              child: _isProcessing
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Confirmar compra',
                      style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // Tarjeta clickeable para editar
  Widget _buildSectionCard(
      {required String title,
      required String content,
      required IconData icon,
      required VoidCallback onEdit}) {
    return Card(
      child: InkWell(
        onTap: onEdit, // <-- AQUÍ SE ACTIVA EL FORMULARIO
        borderRadius: BorderRadius.circular(8),
        child: ListTile(
          leading: Icon(icon, color: const Color(0xFFE2725B)),
          title: Text(title,
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
          subtitle: Text(content,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          trailing: const Icon(Icons.edit, size: 16),
        ),
      ),
    );
  }

  // Formulario deslizable para modificar los datos
  void _editarCampo(String titulo, String valorActual, bool esDireccion) {
    final controller = TextEditingController(text: valorActual);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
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
            Text('Editar $titulo',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: titulo,
                border: const OutlineInputBorder(),
                prefixIcon:
                    Icon(esDireccion ? Icons.location_on : Icons.credit_card),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE2725B),
                  minimumSize: const Size(double.infinity, 50)),
              onPressed: () {
                if (controller.text.trim().isEmpty) return;

                // setState ACTUALIZA LA PANTALLA INMEDIATAMENTE
                setState(() {
                  if (esDireccion) {
                    _direccion = controller.text.trim();
                  } else {
                    _metodoPago = controller.text.trim();
                  }
                });
                Navigator.pop(bottomSheetContext); // Cierra el formulario
              },
              child: const Text('Guardar',
                  style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceSummary(NumberFormat currency) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Producto:'),
              Text(currency.format(widget.publicacion.precio))
            ]),
            const Divider(),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Total:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text(currency.format(widget.publicacion.precio),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18))
            ]),
          ],
        ),
      ),
    );
  }

  void _procesarCompra(BuildContext context, DateTime fechaEntrega) async {
    final auth = context.read<AuthProvider>();
    if (auth.user == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Debes iniciar sesión')));
      return;
    }

    setState(() => _isProcessing = true);

    final nuevaOrden = OrdenModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      compradorId: auth.user!.uid,
      vendedorId: widget.publicacion.vendedorId,
      total: widget.publicacion.precio.toDouble(),
      fecha: DateTime.now(),
      fechaEntrega: fechaEntrega,
      articulos: [widget.publicacion.titulo],
      direccionEnvio: _direccion, // Usa el dato editado por el usuario
      metodoPago: _metodoPago, // Usa el dato editado por el usuario
    );

    try {
      await DatabaseService().createOrden(nuevaOrden);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('¡Compra realizada con éxito!'),
            backgroundColor: Colors.green));
        context.go('/home');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }
}
