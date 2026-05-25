import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/orden_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/database_service.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final dbService = DatabaseService();
    final currencyFormatter =
        NumberFormat.currency(locale: 'es_MX', symbol: '\$');
    final dateFormatter = DateFormat('dd MMM yyyy - hh:mm a', 'es_MX');

    if (user == null) return const Scaffold();

    return Scaffold(
      appBar: AppBar(title: const Text('Historial de Compras')),
      body: StreamBuilder<List<OrdenModel>>(
        stream: dbService.getUserOrdersStream(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
                child: CircularProgressIndicator(
                    color: Theme.of(context).primaryColor));
          }

          final ordenes = snapshot.data ?? [];

          if (ordenes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long,
                          size: 80,
                          color: const Color(0xFFD2B48C).withValues(alpha: 0.5))
                      .animate()
                      .scale(),
                  const SizedBox(height: 16),
                  const Text(
                    'Aún no has realizado ninguna compra.',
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
            itemCount: ordenes.length,
            itemBuilder: (context, i) {
              final orden = ordenes[i];

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                color: Colors.white,
                elevation: 2,
                shadowColor: Colors.black.withValues(alpha: 0.05),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide.none,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.check_circle,
                                  color: Theme.of(context).primaryColor,
                                  size: 20),
                              const SizedBox(width: 8),
                              Text('Orden completada',
                                  style: TextStyle(
                                      color: Theme.of(context).primaryColor,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                          Text(
                            dateFormatter.format(orden.fecha),
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                      const Divider(color: Colors.black12, height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total pagado:',
                              style: TextStyle(
                                  fontSize: 16, color: Color(0xFF4F4F4F))),
                          Text(
                            currencyFormatter.format(orden.total),
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF4F4F4F)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text('ID de Transacción: ${orden.id}',
                          style: const TextStyle(
                              fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: (100 * i).ms).slideX(begin: -0.1);
            },
          );
        },
      ),
    );
  }
}
