import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/database_service.dart';
import '../../../models/usuario_model.dart'; // <--- ESTE IMPORT FALTABA PARA EL ERROR DE UsuarioModel

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isProcessing = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _onRegister(AuthProvider auth) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isProcessing = true);

    try {
      await auth.signUp(
        _emailController.text.trim(),
        _passwordController.text.trim(),
        _nameController.text.trim(),
      );

      if (auth.user != null) {
        final nuevoUsuario = UsuarioModel(
          id: auth.user!.uid,
          nombre: _nameController.text.trim(),
          email: _emailController.text.trim(),
          rol: 'comprador',
          activo: true,
          verificado: false,
        );

        await DatabaseService().saveUser(nuevoUsuario.id, nuevoUsuario);
      }
      if (mounted) {
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Error: $e'), backgroundColor: Colors.redAccent));
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    return Scaffold(
      appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF4F4F4F)),
              onPressed: () => context.pop())),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Text('Crear Cuenta',
                  style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF4F4F4F))),
              const SizedBox(height: 32),
              Form(
                key: _formKey,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                            color: Colors.black12,
                            blurRadius: 20,
                            offset: Offset(0, 8))
                      ]),
                  child: Column(
                    children: [
                      TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                              hintText: 'Nombre',
                              prefixIcon: Icon(Icons.person_outline),
                              filled: true,
                              fillColor: Color(0xFFFFF8DC),
                              border: OutlineInputBorder(
                                  borderSide: BorderSide.none)),
                          validator: (v) {
                            if (v!.isEmpty) {
                              return 'Requerido';
                            }
                            return null;
                          }),
                      const SizedBox(height: 16),
                      TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                              hintText: 'Correo',
                              prefixIcon: Icon(Icons.email_outlined),
                              filled: true,
                              fillColor: Color(0xFFFFF8DC),
                              border: OutlineInputBorder(
                                  borderSide: BorderSide.none)),
                          validator: (v) {
                            if (v!.isEmpty || !v.contains('@')) {
                              return 'Correo inválido';
                            }
                            return null;
                          }),
                      const SizedBox(height: 16),
                      TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                              hintText: 'Contraseña',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                  icon: Icon(_obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility),
                                  onPressed: () => setState(() =>
                                      _obscurePassword = !_obscurePassword)),
                              filled: true,
                              fillColor: const Color(0xFFFFF8DC),
                              border: const OutlineInputBorder(
                                  borderSide: BorderSide.none)),
                          validator: (v) {
                            if (v!.length < 6) {
                              return 'Mínimo 6';
                            }
                            return null;
                          }),
                      const SizedBox(height: 16),
                      TextFormField(
                          controller: _confirmController,
                          obscureText: _obscureConfirm,
                          decoration: InputDecoration(
                              hintText: 'Confirmar Contraseña',
                              prefixIcon: const Icon(Icons.lock_reset),
                              suffixIcon: IconButton(
                                  icon: Icon(_obscureConfirm
                                      ? Icons.visibility_off
                                      : Icons.visibility),
                                  onPressed: () => setState(() =>
                                      _obscureConfirm = !_obscureConfirm)),
                              filled: true,
                              fillColor: const Color(0xFFFFF8DC),
                              border: const OutlineInputBorder(
                                  borderSide: BorderSide.none)),
                          validator: (v) {
                            if (v != _passwordController.text) {
                              return 'No coinciden';
                            }
                            return null;
                          }),
                      const SizedBox(height: 32),
                      ElevatedButton(
                          onPressed:
                              _isProcessing ? null : () => _onRegister(auth),
                          child: _isProcessing
                              ? const CircularProgressIndicator()
                              : const Text('Registrarme')),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
