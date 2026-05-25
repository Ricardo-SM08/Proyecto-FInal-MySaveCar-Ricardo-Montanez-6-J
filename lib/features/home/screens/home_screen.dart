import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../services/database_service.dart';
import '../../../models/publicacion_model.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/auth_provider.dart';
import '../widgets/listing_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseService _dbService = DatabaseService();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Leemos el rol directamente desde tu nuevo AuthProvider
    final authProvider = context.watch<AuthProvider>();
    final String rolActual = authProvider.rol ?? 'comprador';
    final bool esVendedorOAdmin =
        rolActual == 'vendedor' || rolActual == 'admin';

    return Scaffold(
      backgroundColor: const Color(0xFFFAF0E6),
      drawer: Drawer(
        backgroundColor: const Color(0xFFFAF0E6),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  DrawerHeader(
                    decoration:
                        BoxDecoration(color: Theme.of(context).primaryColor),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(Icons.directions_car,
                            color: Colors.white, size: 48),
                        SizedBox(height: 16),
                        Text('Menú Principal',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.person_outline,
                        color: Color(0xFF4F4F4F)),
                    title: const Text('Mi Perfil',
                        style: TextStyle(
                            color: Color(0xFF4F4F4F),
                            fontWeight: FontWeight.bold)),
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/profile');
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.favorite_border,
                        color: Color(0xFF4F4F4F)),
                    title: const Text('Mis Favoritos',
                        style: TextStyle(
                            color: Color(0xFF4F4F4F),
                            fontWeight: FontWeight.bold)),
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/favorites');
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.local_offer_outlined,
                        color: Color(0xFF4F4F4F)),
                    title: const Text('Ofertas',
                        style: TextStyle(
                            color: Color(0xFF4F4F4F),
                            fontWeight: FontWeight.bold)),
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/vendedor-dashboard');
                    },
                  ),
                  ListTile(
                    leading:
                        const Icon(Icons.history, color: Color(0xFF4F4F4F)),
                    title: const Text('Historial de Compras',
                        style: TextStyle(
                            color: Color(0xFF4F4F4F),
                            fontWeight: FontWeight.bold)),
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/order-history');
                    },
                  ),

                  // Validación de Admin (Por correo o por rol)
                  if (authProvider.user?.email == 'rykkychikito@gmail.com' ||
                      rolActual == 'admin') ...[
                    const Divider(color: Colors.grey),
                    ListTile(
                      tileColor: Colors.black12,
                      leading: const Icon(Icons.admin_panel_settings,
                          color: Colors.black87),
                      title: const Text('Panel de Admin',
                          style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold)),
                      onTap: () {
                        Navigator.pop(context);
                        context.push('/admin-dashboard');
                      },
                    ),
                  ],
                ],
              ),
            ),
            // NUEVO BOTÓN DE CERRAR SESIÓN FIJO ABAJO
            const Divider(color: Colors.grey),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text('Cerrar Sesión',
                  style: TextStyle(
                      color: Colors.redAccent, fontWeight: FontWeight.bold)),
              onTap: () async {
                Navigator.pop(context); // Cierra el drawer
                await context.read<AuthProvider>().signOut();
                if (context.mounted) {
                  context
                      .go('/login'); // Redirige al login usando Optimistic UI
                }
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      appBar: AppBar(
        title: const Text('MySaveCar',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.mail_outline),
            onPressed: () => context.push('/inbox'),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () => context.push('/cart'),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Consumer<CartProvider>(
                  builder: (_, cart, ch) => cart.itemCount == 0
                      ? const SizedBox()
                      : Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.secondary,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${cart.itemCount}',
                            style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Busca autos, piezas o insumos...',
                prefixIcon:
                    Icon(Icons.search, color: Theme.of(context).primaryColor),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
            ).animate().slideY(begin: -0.1, duration: 400.ms).fadeIn(),
          ),
          Expanded(
            child: StreamBuilder<List<PublicacionModel>>(
              stream: _dbService.getPublicacionesStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final publicaciones = snapshot.data!.where((pub) {
                  return pub.titulo.toLowerCase().contains(_searchQuery) ||
                      pub.tipo.toLowerCase().contains(_searchQuery);
                }).toList();

                return GridView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: publicaciones.length,
                  itemBuilder: (context, index) {
                    final pub = publicaciones[index];
                    return ListingCard(
                      publicacion: pub,
                      onTap: () => context.push('/listing-detail', extra: pub),
                    ).animate().fadeIn(delay: (index * 50).ms);
                  },
                );
              },
            ),
          ),
        ],
      ),
      // EL BOTÓN FLOTANTE AHORA EVALÚA EL ROL DEL AUTHPROVIDER
      floatingActionButton: esVendedorOAdmin
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/crear-publicacion'),
              backgroundColor: const Color(0xFFE2725B),
              icon: const Icon(Icons.add, color: Colors.white),
              label:
                  const Text('Vender', style: TextStyle(color: Colors.white)),
            )
          : null,
    );
  }
}
