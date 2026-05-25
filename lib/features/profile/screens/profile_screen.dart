import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../models/usuario_model.dart';
import '../../../models/orden_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/database_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final DatabaseService _dbService = DatabaseService();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final firebaseUser = auth.user;
    final currency = NumberFormat.currency(locale: 'es_MX', symbol: '\$');

    if (firebaseUser == null) {
      return const Scaffold(
        backgroundColor: Color(0xFFFAF0E6),
        body: Center(
          child: Text('Inicia sesión para ver tu perfil',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4F4F4F))),
        ),
      );
    }

    return FutureBuilder<UsuarioModel?>(
        future: _dbService.getUser(firebaseUser.uid),
        builder: (context, snapshot) {
          // 1. MIENTRAS CARGA
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          }

          // 2. SI FIRESTORE LANZA UN ERROR (Reglas de seguridad, índices, etc.)
          if (snapshot.hasError) {
            return Scaffold(
              backgroundColor: const Color(0xFFFAF0E6),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    'Error de Firestore: ${snapshot.error}',
                    style: const TextStyle(
                        color: Colors.red, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          }

          final usuarioDB = snapshot.data;

          // 3. SI EL USUARIO NO EXISTE EN LA COLECCIÓN DE FIRESTORE
          if (usuarioDB == null) {
            return Scaffold(
              backgroundColor: const Color(0xFFFAF0E6),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.person_off_outlined,
                          size: 80, color: Color(0xFFE2725B)),
                      const SizedBox(height: 16),
                      const Text(
                        'Tu cuenta de autenticación está activa, pero no encontramos tu perfil en Firestore.',
                        textAlign: TextAlign.center,
                        style:
                            TextStyle(fontSize: 16, color: Color(0xFF4F4F4F)),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE2725B),
                          minimumSize: const Size(200, 50),
                        ),
                        onPressed: () async {
                          final nuevoUsuario = UsuarioModel(
                            id: firebaseUser.uid,
                            nombre: firebaseUser.displayName ?? 'Usuario Nuevo',
                            email: firebaseUser.email ?? '',
                            rol: 'comprador',
                          );
                          try {
                            await _dbService.saveUser(
                                firebaseUser.uid, nuevoUsuario);
                            setState(() {}); // Recarga el FutureBuilder
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text('Error al inicializar: $e'),
                                backgroundColor: Colors.red));
                          }
                        },
                        child: const Text('Inicializar Mi Perfil',
                            style:
                                TextStyle(color: Colors.white, fontSize: 16)),
                      )
                    ],
                  ),
                ),
              ),
            );
          }

          return Scaffold(
            backgroundColor: const Color(0xFFF5F5F5),
            appBar: AppBar(
              title: const Text('Mi Perfil',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              backgroundColor: const Color(0xFFE2725B),
              elevation: 0,
            ),
            body: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    color: const Color(0xFFE2725B),
                    width: double.infinity,
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundColor: Colors.white,
                              backgroundImage: usuarioDB.fotoUrl != null &&
                                      usuarioDB.fotoUrl!.isNotEmpty
                                  ? NetworkImage(usuarioDB.fotoUrl!)
                                  : null,
                              child: usuarioDB.fotoUrl == null ||
                                      usuarioDB.fotoUrl!.isEmpty
                                  ? const Icon(Icons.person,
                                      size: 50, color: Color(0xFFE2725B))
                                  : null,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: CircleAvatar(
                                radius: 18,
                                backgroundColor: Colors.white,
                                child: IconButton(
                                  icon: const Icon(Icons.camera_alt,
                                      size: 16, color: Color(0xFFE2725B)),
                                  onPressed: () => _editarCampoTexto(
                                      context,
                                      'URL de Foto',
                                      usuarioDB.fotoUrl ?? '',
                                      usuarioDB,
                                      (val) => _actualizarUsuario(usuarioDB,
                                          foto: val)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          usuarioDB.nombre,
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                        Text(
                          usuarioDB.email,
                          style: const TextStyle(
                              fontSize: 14, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Mis Datos de Compra',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4F4F4F))),
                        const SizedBox(height: 10),
                        _buildMenuCard(
                          title: 'Dirección de envío',
                          subtitle:
                              usuarioDB.direccion ?? 'No configurada todavía',
                          icon: Icons.location_on_outlined,
                          onTap: () => _editarCampoTexto(
                              context,
                              'Dirección',
                              usuarioDB.direccion ?? '',
                              usuarioDB,
                              (val) => _actualizarUsuario(usuarioDB, dir: val)),
                        ),
                        _buildMenuCard(
                          title: 'Método de pago predeterminado',
                          subtitle:
                              usuarioDB.metodoPago ?? 'No configurado todavía',
                          icon: Icons.credit_card_outlined,
                          onTap: () => _editarCampoTexto(
                              context,
                              'Método de Pago',
                              usuarioDB.metodoPago ?? '',
                              usuarioDB,
                              (val) =>
                                  _actualizarUsuario(usuarioDB, pago: val)),
                        ),
                        const SizedBox(height: 24),
                        const Text('Mis Pedidos Recientes',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4F4F4F))),
                        const SizedBox(height: 10),
                        StreamBuilder<List<OrdenModel>>(
                          stream: _dbService.getUserOrdersStream(usuarioDB.id),
                          builder: (context, streamSnapshot) {
                            if (streamSnapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                  child: Padding(
                                      padding: EdgeInsets.all(20),
                                      child: CircularProgressIndicator()));
                            }
                            if (!streamSnapshot.hasData ||
                                streamSnapshot.data!.isEmpty) {
                              return const Card(
                                child: ListTile(
                                  leading: Icon(Icons.shopping_bag_outlined,
                                      color: Colors.grey),
                                  title: Text('Aún no has realizado compras'),
                                ),
                              );
                            }

                            final ordenes = streamSnapshot.data!;
                            return ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: ordenes.length,
                              itemBuilder: (context, index) {
                                final orden = ordenes[index];
                                final fechaStr = DateFormat('dd/MM/yyyy')
                                    .format(orden.fecha);

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    leading: const Icon(Icons.local_shipping,
                                        color: Colors.green),
                                    title: Text(orden.articulos.isNotEmpty
                                        ? orden.articulos.first.toString()
                                        : 'Pedido'),
                                    subtitle: Text(
                                        'Compra: $fechaStr\nEnvío a: ${orden.direccionEnvio}'),
                                    trailing: Text(currency.format(orden.total),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFFE2725B))),
                                    isThreeLine: true,
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        });
  }

  Widget _buildMenuCard(
      {required String title,
      required String subtitle,
      required IconData icon,
      required VoidCallback onTap}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: const Color(0xFFE2725B)),
        title: Text(title,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4F4F4F))),
        subtitle: Text(subtitle,
            style: const TextStyle(fontSize: 13, color: Colors.grey)),
        trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
      ),
    );
  }

  void _editarCampoTexto(BuildContext context, String campo, String valorActual,
      UsuarioModel user, Function(String) onGuardar) {
    final controller = TextEditingController(text: valorActual);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Modificar $campo'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: 'Introduce tu $campo'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE2725B)),
            onPressed: () {
              onGuardar(controller.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Guardar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _actualizarUsuario(UsuarioModel usuarioActual,
      {String? dir, String? pago, String? foto}) async {
    final usuarioActualizado = UsuarioModel(
      id: usuarioActual.id,
      nombre: usuarioActual.nombre,
      email: usuarioActual.email,
      telefono: usuarioActual.telefono,
      rol: usuarioActual.rol,
      activo: usuarioActual.activo,
      verificado: usuarioActual.verificado,
      tipoVendedor: usuarioActual.tipoVendedor,
      nombreNegocio: usuarioActual.nombreNegocio,
      rfc: usuarioActual.rfc,
      direccion: dir ?? usuarioActual.direccion,
      metodoPago: pago ?? usuarioActual.metodoPago,
      fotoUrl: foto ?? usuarioActual.fotoUrl,
    );

    try {
      await _dbService.saveUser(usuarioActual.id, usuarioActualizado);
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Perfil actualizado correctamente'),
            backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: Colors.red));
      }
    }
  }
}
