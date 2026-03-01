import 'package:flutter/material.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & Sicurezza GDPR')),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('INFORMATIVA SULLA PRIVACY (GDPR)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            Text('1. Titolare del Trattamento\nIl titolare del trattamento dei dati è il proprietario del salone. I dati vengono salvati in modo sicuro sui server europei di Google Cloud (Firebase).'),
            SizedBox(height: 16),
            Text('2. Dati Raccolti\nRaccogliamo solo Nome, Email, Numero di Telefono (se fornito) e storico appuntamenti ai fini dell\'erogazione del servizio e per prevenire l\'overbooking.'),
            SizedBox(height: 16),
            Text('3. Pagamenti (Stripe)\nI dati delle carte di credito NON passano mai per i nostri server. Vengono processati tramite tokenizzazione bancaria sicura fornita da Stripe Inc.'),
            SizedBox(height: 16),
            Text('4. Diritto all\'oblio\nOgni cliente può richiedere l\'eliminazione totale del proprio account e dei propri dati contattando il salone. L\'eliminazione è irreversibile.'),
          ],
        ),
      ),
    );
  }
}