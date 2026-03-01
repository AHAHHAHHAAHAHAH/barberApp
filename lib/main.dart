import 'dart:io' show Platform; // Aggiungi questo import in alto!
import 'package:flutter/foundation.dart' show kIsWeb; // Aggiungi questo import!

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

import 'firebase_options.dart'; 
import 'core/router/app_router.dart'; 

import 'package:intl/date_symbol_data_local.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('it_IT', null);

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // --- LA MAGIA È QUI ---
  // Inizializziamo Stripe SOLO se siamo su Android o iOS
  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    Stripe.publishableKey = 'pk_test_51T47ZHIpRuMoELHR2QojZOCFkcJBjiTUfcPr9aLHGNG9ukKClB0saGxxXubvUhNyCSD4h7UFPRFKwUKVoqgpOKgB00IZmvIAS0';
    await Stripe.instance.applySettings();
  } else {
    debugPrint('⚠️ Stripe non inizializzato: piattaforma non supportata (es. Windows).');
  }

  runApp(
    const ProviderScope(
      child: BarberApp(),
    ),
  );
}

// ... il resto del file rimane uguale (classe BarberApp)

class BarberApp extends ConsumerWidget {
  const BarberApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ascoltiamo il provider del router per la navigazione dinamica!
    // Questo è il collegamento magico che fa sparire tutto il rosso.
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Barber App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Un tema scuro, minimale ed elegante, perfetto per un salone di barbieri
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.amber, // Un tocco di oro/ambra sui dettagli
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
        ),
      ),
      // Passiamo il nostro GoRouter a MaterialApp
      routerConfig: router, 
    );
  }
}