import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/database_service.dart';

class BecomeVendedorScreen extends StatefulWidget {
  const BecomeVendedorScreen({super.key});

  @override
  State<BecomeVendedorScreen> createState() => _BecomeVendedorScreenState();
}

class _BecomeVendedorScreenState extends State<BecomeVendedorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _telefonoController = TextEditingController();
  final _negocioController = TextEditingController();
  final _rfcController = TextEditingController();
  String _tipoVendedor = 'particular';
  bool _isProcessing = false;

  @override
  void dispose() {
    _telefonoController.dispose();
    _negocioController.dispose();
    _rfcController.dispose();
    super.dispose();
  }

  void _registrarVendedor(String uid) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isProcessing = true);
    final dbService = DatabaseService();

    final datos = {
      'tipoVendedor': _tipoVendedor,
      'nombreNegocio': _negocioController.text.trim().isEmpty
          ? 'Particular'
          : _negocioController.text.trim(),
      'rfc': _rfcController.text.trim().toUpperCase(),
      'telefono': _telefonoController.text.trim(),
    };

    try {
      await dbService.upgradeToVendedor(uid, datos);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
                '¡Felicidades! Ahora eres vendedor. Reinicia la app.',
                style: TextStyle(color: Colors.white)),
            backgroundColor: Theme.of(context).primaryColor,
          ),
        );
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Error: $e'), backgroundColor: Colors.redAccent));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const Scaffold();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF0E6),
      appBar: AppBar(title: const Text('Registro Vendedor')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.storefront,
                      size: 80, color: Theme.of(context).primaryColor)
                  .animate()
                  .scale(),
              const SizedBox(height: 16),
              const Text(
                'Comienza a vender tus autos y refacciones hoy mismo.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF4F4F4F),
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 32),
              DropdownButtonFormField<String>(
                initialValue: _tipoVendedor,
                style: const TextStyle(color: Color(0xFF4F4F4F), fontSize: 16),
                decoration: InputDecoration(
                  labelText: 'Tipo de Cuenta',
                  labelStyle: TextStyle(
                      color: const Color(0xFF4F4F4F).withValues(alpha: 0.7)),
                  filled: true,
                  fillColor: const Color(0xFFFFF8DC),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: Theme.of(context).primaryColor, width: 1.5),
                  ),
                ),
                dropdownColor: Colors.white,
                items: const [
                  DropdownMenuItem(
                      value: 'particular',
                      child: Text('Particular / Persona Física')),
                  DropdownMenuItem(
                      value: 'agencia',
                      child: Text('Agencia / Empresa de Refacciones')),
                ],
                onChanged: (val) => setState(() => _tipoVendedor = val!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _telefonoController,
                keyboardType: TextInputType.phone,
                style: const TextStyle(color: Color(0xFF4F4F4F), fontSize: 16),
                decoration: InputDecoration(
                  labelText: 'Número de Teléfono',
                  labelStyle: TextStyle(
                      color: const Color(0xFF4F4F4F).withValues(alpha: 0.7)),
                  prefixIcon: Icon(Icons.phone,
                      color: Theme.of(context).colorScheme.secondary),
                  filled: true,
                  fillColor: const Color(0xFFFFF8DC),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: Theme.of(context).primaryColor, width: 1.5),
                  ),
                ),
                validator: (val) {
                  // <--- CORRECCIÓN AQUÍ --->
                  if (val == null || val.isEmpty) {
                    return 'Ingresa un teléfono de contacto';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _negocioController,
                style: const TextStyle(color: Color(0xFF4F4F4F), fontSize: 16),
                decoration: InputDecoration(
                  labelText: _tipoVendedor == 'agencia'
                      ? 'Nombre de la Agencia / Negocio'
                      : 'Nombre comercial (Opcional)',
                  labelStyle: TextStyle(
                      color: const Color(0xFF4F4F4F).withValues(alpha: 0.7)),
                  prefixIcon: Icon(Icons.business,
                      color: Theme.of(context).colorScheme.secondary),
                  filled: true,
                  fillColor: const Color(0xFFFFF8DC),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: Theme.of(context).primaryColor, width: 1.5),
                  ),
                ),
                validator: (val) {
                  // <--- CORRECCIÓN AQUÍ --->
                  if (_tipoVendedor == 'agencia' &&
                      (val == null || val.isEmpty)) {
                    return 'Ingresa el nombre de tu empresa';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _rfcController,
                style: const TextStyle(color: Color(0xFF4F4F4F), fontSize: 16),
                decoration: InputDecoration(
                  labelText: 'RFC Fiscal',
                  labelStyle: TextStyle(
                      color: const Color(0xFF4F4F4F).withValues(alpha: 0.7)),
                  prefixIcon: Icon(Icons.badge,
                      color: Theme.of(context).colorScheme.secondary),
                  filled: true,
                  fillColor: const Color(0xFFFFF8DC),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: Theme.of(context).primaryColor, width: 1.5),
                  ),
                ),
                validator: (val) {
                  // <--- CORRECCIÓN AQUÍ --->
                  if (val == null || val.length < 12) {
                    return 'Ingresa un RFC válido (12 o 13 caracteres)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              _isProcessing
                  ? Center(
                      child: CircularProgressIndicator(
                          color: Theme.of(context).primaryColor))
                  : ElevatedButton(
                      onPressed: () => _registrarVendedor(user.uid),
                      child: const Text('Dar de Alta Cuenta',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
