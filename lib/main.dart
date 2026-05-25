import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';
import 'core/routing/app_router.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_MX');

  // Inicialización de Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Configuración de Persistencia para que la app se sienta instantánea
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  runApp(const MySaveCar());
}

class MySaveCar extends StatelessWidget {
  const MySaveCar({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: Builder(builder: (context) {
        return MaterialApp.router(
          title: 'MySaveCar',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFFAF0E6),
            primaryColor: const Color(0xFFE2725B),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFE2725B),
              primary: const Color(0xFFE2725B),
              secondary: const Color(0xFFD2B48C),
              surface: Colors.white,
            ),
            textTheme: GoogleFonts.urbanistTextTheme(
              TextTheme(
                displayLarge: const TextStyle(
                    color: Color(0xFF4F4F4F), fontWeight: FontWeight.bold),
                titleLarge: const TextStyle(
                    color: Color(0xFF4F4F4F), fontWeight: FontWeight.bold),
                bodyMedium: GoogleFonts.inter(color: const Color(0xFF4F4F4F)),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE2725B),
                foregroundColor: const Color(0xFFFAF0E6),
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 5,
                shadowColor: const Color(0xFFE2725B).withValues(alpha: 0.3),
              ),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              elevation: 0,
              centerTitle: false,
              titleTextStyle: TextStyle(
                  color: Color(0xFF4F4F4F),
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
              iconTheme: IconThemeData(color: Color(0xFF4F4F4F)),
            ),
          ),
          routerConfig: AppRouter.createRouter(context),
        );
      }),
    );
  }
}
