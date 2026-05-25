import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../models/publicacion_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/database_service.dart';

class CreateListingScreen extends StatefulWidget {
  const CreateListingScreen({super.key});

  @override
  State<CreateListingScreen> createState() => _CreateListingScreenState();
}

class _CreateListingScreenState extends State<CreateListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _precioController = TextEditingController();
  final _imagenUrlController = TextEditingController();

  String _tipoSeleccionado = 'vehiculo'; // <--- Por defecto es vehículo
  bool _isProcessing = false;
  String _previewUrl = ''; // <--- NUEVO: Para la vista previa de la imagen

  @override
  void initState() {
    super.initState();
    // <--- NUEVO: Escuchamos el campo de texto de la URL en tiempo real
    _imagenUrlController.addListener(() {
      setState(() {
        _previewUrl = _imagenUrlController.text.trim();
      });
    });
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    _precioController.dispose();
    _imagenUrlController.dispose();
    super.dispose();
  }

  void _publicarArticulo() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final auth = context.read<AuthProvider>();
    if (auth.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes iniciar sesión para publicar')),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final nuevaPublicacion = PublicacionModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        vendedorId: auth.user!.uid,
        titulo: _tituloController.text.trim(),
        descripcion: _descripcionController.text.trim(),
        precio: double.parse(_precioController.text.trim()),
        imagenes: [_imagenUrlController.text.trim()],
        estado: 'activa',
        tipo: _tipoSeleccionado,
        fecha: DateTime.now(),
      );

      await DatabaseService().createPublicacion(nuevaPublicacion);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('¡Publicación creada con éxito!'),
              backgroundColor: Colors.green),
        );
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error al publicar: $e'),
              backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Vender un artículo',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFE2725B),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Detalles del producto',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4F4F4F))),
              const SizedBox(height: 16),

              // TIPO DE PUBLICACIÓN
              DropdownButtonFormField<String>(
                initialValue: _tipoSeleccionado,
                decoration: const InputDecoration(
                  labelText: 'Tipo de artículo',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: const [
                  DropdownMenuItem(value: 'vehiculo', child: Text('Vehículo')),
                  DropdownMenuItem(
                      value: 'repuesto', child: Text('Autoparte / Repuesto')),
                ],
                onChanged: (value) {
                  setState(() {
                    _tipoSeleccionado = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              // TÍTULO
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título de la publicación',
                  hintText: 'Ej. Ford Mustang 1970',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.directions_car),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa un título';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // PRECIO
              TextFormField(
                controller: _precioController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Precio (MXN)',
                  hintText: 'Ej. 52000',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa un precio';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Ingresa un número válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // IMAGEN URL
              TextFormField(
                controller: _imagenUrlController,
                decoration: const InputDecoration(
                  labelText: 'URL de la imagen (GitHub Raw)',
                  hintText: 'Pega el link de la foto aquí',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.image_outlined),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Necesitas al menos una foto';
                  }
                  if (!value.startsWith('http')) {
                    return 'Ingresa un enlace válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // <--- NUEVO: VISTA PREVIA DE LA IMAGEN --->
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: _previewUrl.startsWith('http')
                    ? Image.network(
                        _previewUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.broken_image,
                                size: 50, color: Colors.grey),
                            Text('No se pudo cargar la imagen',
                                style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image_search,
                              size: 50, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('Pega la URL para ver la imagen',
                              style: TextStyle(color: Colors.grey)),
                        ],
                      ),
              ),
              const SizedBox(height: 16),

              // DESCRIPCIÓN
              TextFormField(
                controller: _descripcionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  hintText:
                      'Describe las condiciones, kilometraje, detalles...',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa una descripción';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // BOTÓN PUBLICAR
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE2725B)),
                  onPressed: _isProcessing ? null : _publicarArticulo,
                  child: _isProcessing
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Publicar ahora',
                          style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
