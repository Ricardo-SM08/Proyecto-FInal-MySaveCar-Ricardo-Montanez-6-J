import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../models/usuario_model.dart';
import '../../../models/publicacion_model.dart';
import '../../../models/orden_model.dart';
import '../../../services/database_service.dart';
import '../../../providers/auth_provider.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final DatabaseService _dbService = DatabaseService();
  String _coleccionActiva = 'usuarios';

  final Color _primaryColor = const Color(0xFFE2725B);
  final Color _bgColor = const Color(0xFFF5F5F5);
  final Color _textColor = const Color(0xFF4F4F4F);

  final List<Map<String, dynamic>> _menuItems = [
    {'id': 'usuarios', 'titulo': 'Usuarios', 'icono': Icons.people},
    {
      'id': 'publicaciones',
      'titulo': 'Publicaciones',
      'icono': Icons.storefront
    },
    {
      'id': 'ordenes',
      'titulo': 'Órdenes / Ventas',
      'icono': Icons.receipt_long
    },
    {'id': 'resenas', 'titulo': 'Reseñas', 'icono': Icons.star_rate},
    {'id': 'ofertas', 'titulo': 'Ofertas', 'icono': Icons.local_offer},
    {'id': 'chats', 'titulo': 'Chats', 'icono': Icons.chat},
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    // Protección doble: Correo o Rol de Admin
    if (authProvider.user?.email != 'rykkychikito@gmail.com' &&
        authProvider.rol != 'admin') {
      return const Scaffold(
          body: Center(
              child: Text('Acceso Denegado. Privilegios insuficientes.')));
    }

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: Text('Admin | ${_coleccionActiva.toUpperCase()}',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: _textColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: _buildSidebar(),
      body: _buildContenidoPrincipal(),
      // NUEVO: BOTÓN PARA CREAR (CREATE DE CRUD)
      floatingActionButton: FloatingActionButton(
        backgroundColor: _primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _mostrarDialogoCrear(_coleccionActiva),
      ),
    );
  }

  Widget _buildSidebar() {
    return Drawer(
      backgroundColor: const Color(0xFFFAF0E6),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            color: _textColor,
            child: const SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.admin_panel_settings,
                      color: Colors.white, size: 50),
                  SizedBox(height: 10),
                  Text('MySaveCar',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                  Text('Panel de Control',
                      style: TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: _menuItems.length,
              itemBuilder: (context, index) {
                final item = _menuItems[index];
                final bool isActive = _coleccionActiva == item['id'];

                return ListTile(
                  leading: Icon(item['icono'],
                      color: isActive ? _primaryColor : _textColor),
                  title: Text(item['titulo'],
                      style: TextStyle(
                          color: isActive ? _primaryColor : _textColor,
                          fontWeight:
                              isActive ? FontWeight.bold : FontWeight.normal)),
                  tileColor: isActive
                      ? _primaryColor.withValues(alpha: 0.1)
                      : Colors.transparent,
                  onTap: () {
                    setState(() => _coleccionActiva = item['id']);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContenidoPrincipal() {
    switch (_coleccionActiva) {
      case 'usuarios':
        return _buildUsuariosView();
      case 'publicaciones':
        return _buildPublicacionesView();
      case 'ordenes':
        return _buildOrdenesView();
      default:
        return _buildGenericView(_coleccionActiva);
    }
  }

  Widget _buildUsuariosView() {
    return StreamBuilder<List<UsuarioModel>>(
      stream: _dbService.getAllUsersStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final items = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final user = items[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                    backgroundColor: _primaryColor,
                    child: Text(
                        user.nombre.isNotEmpty
                            ? user.nombre[0].toUpperCase()
                            : '?',
                        style: const TextStyle(color: Colors.white))),
                title: Text(user.nombre,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${user.email} | Rol: ${user.rol}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ESTE ES EL BOTON PARA VOLVER VENDEDOR A ALGUIEN
                    IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _editarRolUsuario(user)),
                    IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () =>
                            _confirmarEliminacion('usuarios', user.id)),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPublicacionesView() {
    final currency = NumberFormat.currency(locale: 'es_MX', symbol: '\$');
    return StreamBuilder<List<PublicacionModel>>(
      stream: _dbService.getPublicacionesStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final items = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final pub = items[index];
            return Card(
              child: ListTile(
                title: Text(pub.titulo,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                    'Estado: ${pub.estado} | Precio: ${currency.format(pub.precio)}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                        icon: Icon(
                            pub.estado == 'activa'
                                ? Icons.pause_circle
                                : Icons.play_circle,
                            color: Colors.orange),
                        onPressed: () => _dbService.updateDocument(
                                'publicaciones', pub.id, {
                              'estado':
                                  pub.estado == 'activa' ? 'pausada' : 'activa'
                            })),
                    IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () =>
                            _confirmarEliminacion('publicaciones', pub.id)),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildOrdenesView() {
    final currency = NumberFormat.currency(locale: 'es_MX', symbol: '\$');
    return StreamBuilder<List<OrdenModel>>(
      stream: _dbService.getAllOrdersStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final items = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final orden = items[index];
            final fecha = DateFormat('dd/MM/yyyy HH:mm').format(orden.fecha);
            return Card(
              child: ListTile(
                title: Text('Orden: ${orden.id.substring(0, 8)}...'),
                subtitle: Text(
                    'Fecha: $fecha\nArtículos: ${orden.articulos.join(", ")}'),
                isThreeLine: true,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(currency.format(orden.total),
                        style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () =>
                          _confirmarEliminacion('ordenes', orden.id),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildGenericView(String collection) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _dbService.getGenericCollectionStream(collection),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final items = snapshot.data!;
        if (items.isEmpty)
          return Center(child: Text('No hay datos en $collection'));

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final doc = items[index];
            final docId = doc['id'];

            return Card(
              child: ExpansionTile(
                title: Text('Documento ID: $docId',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(doc.toString()),
                  ),
                  OverflowBar(
                    children: [
                      TextButton.icon(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        label: const Text('Eliminar',
                            style: TextStyle(color: Colors.red)),
                        onPressed: () =>
                            _confirmarEliminacion(collection, docId),
                      )
                    ],
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- MÉTODOS CRUD INTERNOS ---

  void _confirmarEliminacion(String coleccion, String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Advertencia'),
        content: Text(
            '¿Estás seguro de eliminar este registro de la colección "$coleccion"? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              await _dbService.deleteDocument(coleccion, id);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Registro eliminado')));
            },
            child:
                const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _editarRolUsuario(UsuarioModel user) {
    String nuevoRol = user.rol;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Editar Rol: ${user.nombre}'),
        content: DropdownButtonFormField<String>(
          value: nuevoRol, // <-- CORRECCIÓN DE VALUE
          items: const [
            DropdownMenuItem(value: 'comprador', child: Text('Comprador')),
            DropdownMenuItem(value: 'vendedor', child: Text('Vendedor')),
            DropdownMenuItem(value: 'admin', child: Text('Administrador')),
          ],
          onChanged: (val) => nuevoRol = val!,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _primaryColor),
            onPressed: () async {
              await _dbService
                  .updateDocument('usuarios', user.id, {'rol': nuevoRol});
              if (!context.mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Rol actualizado')));
            },
            child: const Text('Guardar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoCrear(String coleccion) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(
              'La creación manual para la colección "$coleccion" se maneja desde la aplicación del usuario o vendedor para asegurar la estructura de datos correcta.')),
    );
  }
}
