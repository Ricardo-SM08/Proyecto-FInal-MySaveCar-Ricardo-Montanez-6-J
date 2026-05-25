import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/oferta_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/database_service.dart';

class VendedorDashboardScreen extends StatelessWidget {
  const VendedorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final dbService = DatabaseService();
    final currencyFormatter =
        NumberFormat.currency(locale: 'es_MX', symbol: '\$');

    if (user == null) return const Scaffold();

    return DefaultTabController(
      length: 1,
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF0E6), // Fondo Beige
        appBar: AppBar(
          title: const Text('Panel de Ventas'),
          bottom: TabBar(
            indicatorColor: Theme.of(context).primaryColor,
            labelColor: Theme.of(context).primaryColor,
            unselectedLabelColor:
                const Color(0xFF4F4F4F).withValues(alpha: 0.5),
            tabs: const [
              Tab(icon: Icon(Icons.gavel), text: 'Ofertas Recibidas'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            StreamBuilder<List<OfertaModel>>(
              stream: dbService.getVendedorOfertasStream(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                      child: CircularProgressIndicator(
                          color: Theme.of(context).primaryColor));
                }

                final ofertas = snapshot.data ?? [];

                if (ofertas.isEmpty) {
                  return Center(
                      child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox,
                          size: 80,
                          color:
                              const Color(0xFFD2B48C).withValues(alpha: 0.5)),
                      const SizedBox(height: 16),
                      const Text('Aún no has recibido ofertas.',
                          style: TextStyle(
                              color: Color(0xFF4F4F4F),
                              fontSize: 16,
                              fontWeight: FontWeight.w500)),
                    ],
                  ));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: ofertas.length,
                  itemBuilder: (context, i) {
                    final of = ofertas[i];

                    Color estadoColor =
                        const Color(0xFFD2B48C); // Color pendiente (Tan)

                    if (of.estado == 'aceptada') {
                      estadoColor = Colors.green;
                    }
                    if (of.estado == 'rechazada') {
                      estadoColor = Colors.redAccent;
                    }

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
                                const Text('Oferta por vehículo',
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 14)),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                      color: estadoColor.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8)),
                                  child: Text(of.estado.toUpperCase(),
                                      style: TextStyle(
                                          color: estadoColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              currencyFormatter.format(of.montoOfrecido),
                              style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF4F4F4F)),
                            ),
                            const SizedBox(height: 16),
                            if (of.estado == 'pendiente') ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.redAccent,
                                        side: const BorderSide(
                                            color: Colors.redAccent),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 14),
                                      ),
                                      onPressed: () =>
                                          dbService.updateOfertaEstado(
                                              of.id, 'rechazada'),
                                      child: const Text('Rechazar',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            Theme.of(context).primaryColor,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 14),
                                      ),
                                      onPressed: () =>
                                          dbService.updateOfertaEstado(
                                              of.id, 'aceptada'),
                                      child: const Text('Aceptar',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ],
                              ),
                            ]
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: (100 * i).ms).slideY(begin: 0.1);
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
