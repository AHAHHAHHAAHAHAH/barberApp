import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'statistics_provider.dart';

class AdminStatisticsScreen extends ConsumerWidget {
  const AdminStatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(statisticsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Statistiche Reali'), backgroundColor: Colors.deepOrange[800]),
      body: statsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Errore: $err')),
        data: (stats) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Text('Riepilogo di Oggi', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              _buildStatCard('Incasso di Oggi', '€ ${stats['todayRevenue'].toStringAsFixed(2)}', Icons.euro, Colors.green),
              const SizedBox(height: 16),
              _buildStatCard('Appuntamenti Oggi', '${stats['todayAppointments']}', Icons.calendar_today, Colors.blue),
              
              const Padding(
                padding: EdgeInsets.only(top: 32.0, bottom: 8.0),
                child: Text('Andamento Mensile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              _buildStatCard('Incasso Mensile', '€ ${stats['monthRevenue'].toStringAsFixed(2)}', Icons.account_balance_wallet, Colors.purple),
              const SizedBox(height: 16),
              _buildStatCard('Appuntamenti Mese', '${stats['monthAppointments']}', Icons.people, Colors.amber),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
              child: Icon(icon, size: 36, color: color),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}