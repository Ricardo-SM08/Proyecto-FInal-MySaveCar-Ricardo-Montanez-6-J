import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isProcessing = false;
  bool _obscurePassword = true; // <--- ESTADO PARA EL OJO DE CONTRASEÑA

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin(AuthProvider auth) {
    if (!_formKey.currentState!.validate()) return;

    // Guardamos las variables antes de la ejecución asíncrona
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // Capturamos el ScaffoldMessenger antes de navegar por si el widget se desmonta
    final messenger = ScaffoldMessenger.of(context);

    // 1. NAVEGACIÓN OPTIMISTA INMEDIATA
    // Asumo que tu ruta principal es '/home'. Cambia '/home' si tu ruta se llama distinto.
    context.go('/home');

    // 2. EJECUCIÓN EN SEGUNDO PLANO (Sin 'await')
    auth.signIn(email, password).catchError((e) {
      // 3. SI FALLA: Regresamos al usuario a la pantalla de login y mostramos el error
      if (mounted) {
        context.go(
            '/login'); // Cambia esto si tu ruta de login es diferente (ej. '/')
        messenger.showSnackBar(
          SnackBar(
              content: Text('Error: $e'), backgroundColor: Colors.redAccent),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Hero(
                  tag: 'app_logo',
                  child: Icon(Icons.directions_car,
                      size: 80, color: Color(0xFFE2725B)),
                ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
                const SizedBox(height: 16),
                const Text('MySaveCar',
                    style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF4F4F4F),
                        letterSpacing: -1)),
                const SizedBox(height: 8),
                const Text('Bienvenido de vuelta',
                    style: TextStyle(fontSize: 16, color: Color(0xFF4F4F4F))),
                const SizedBox(height: 48),
                Form(
                  key: _formKey,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 8))
                      ],
                      border: Border.all(color: Colors.white),
                    ),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(
                              color: Color(0xFF4F4F4F), fontSize: 16),
                          decoration: InputDecoration(
                            hintText: 'Correo Electrónico',
                            hintStyle: TextStyle(
                                color: const Color(0xFF4F4F4F)
                                    .withValues(alpha: 0.5)),
                            prefixIcon: const Icon(Icons.email_outlined,
                                color: Color(0xFFD2B48C)),
                            filled: true,
                            fillColor: const Color(0xFFFFF8DC),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 16),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none),
                            focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                    color: Color(0xFFE2725B), width: 1.5)),
                          ),
                          validator: (value) =>
                              value!.isEmpty ? 'Ingresa tu correo' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          obscureText:
                              _obscurePassword, // <--- VARIABLE DE VISIBILIDAD
                          style: const TextStyle(
                              color: Color(0xFF4F4F4F), fontSize: 16),
                          decoration: InputDecoration(
                            hintText: 'Contraseña',
                            hintStyle: TextStyle(
                                color: const Color(0xFF4F4F4F)
                                    .withValues(alpha: 0.5)),
                            prefixIcon: const Icon(Icons.lock_outlined,
                                color: Color(0xFFD2B48C)),

                            // <--- BOTÓN DEL OJO --->
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: const Color(0xFFD2B48C),
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),

                            filled: true,
                            fillColor: const Color(0xFFFFF8DC),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 16),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none),
                            focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                    color: Color(0xFFE2725B), width: 1.5)),
                          ),
                          validator: (value) =>
                              value!.length < 6 ? 'Mínimo 6 caracteres' : null,
                        ),
                        const SizedBox(height: 32),
                        ElevatedButton(
                          onPressed:
                              _isProcessing ? null : () => _onLogin(auth),
                          child: _isProcessing
                              ? const CircularProgressIndicator(
                                  color: Color(0xFFFAF0E6))
                              : const Text('Ingresar',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5)),
                        ),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: () => context
                              .push('/register'), // <--- NAVEGACIÓN CORREGIDA
                          child: const Text(
                            '¿No tienes cuenta? Regístrate aquí',
                            style: TextStyle(
                                color: Color(0xFF4F4F4F),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                decoration: TextDecoration.underline,
                                decorationColor: Color(0xFFE2725B)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
