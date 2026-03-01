import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../auth/auth_provider.dart';
import 'push_notifications_service.dart';

// Provider che legge i dati dell'utente in tempo reale per capire se ha le notifiche attive
final userProfileProvider = StreamProvider.family<Map<String, dynamic>, String>((ref, userId) {
  return FirebaseFirestore.instance.collection('users').doc(userId).snapshots().map((doc) => doc.data() ?? {});
});

class AdminSettingsScreen extends ConsumerWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).user;
    
    // Se l'utente non è caricato per qualche motivo, mostriamo un caricamento
    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    // Ascoltiamo in tempo reale il profilo di questo utente
    final userProfileAsync = ref.watch(userProfileProvider(user.uid));

    return Scaffold(
      appBar: AppBar(title: const Text('Impostazioni'), backgroundColor: Colors.grey[900]),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.access_time, color: Colors.amber),
                  title: const Text('Orari di Apertura'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/admin/settings/hours'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.content_cut, color: Colors.blueGrey),
                  title: const Text('Gestione Barbieri (Staff)'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/admin/barbers'),
                ),
                const Divider(),
                
                // INTERRUTTORE REALE DELLE NOTIFICHE
                userProfileAsync.when(
                  loading: () => const ListTile(title: Text('Caricamento impostazioni notifiche...')),
                  error: (e, st) => ListTile(title: Text('Errore notifiche: $e')),
                  data: (profile) {
                    // Controlliamo se nel DB c'è scritto true o false (di default false)
                    final isPushEnabled = profile['pushEnabled'] ?? false;
                    
                    return SwitchListTile(
                      secondary: const Icon(Icons.notifications, color: Colors.teal),
                      title: const Text('Notifiche Push'),
                      subtitle: const Text('Ricevi avvisi per nuove prenotazioni'),
                      activeColor: Colors.amber,
                      value: isPushEnabled,
                      onChanged: (bool value) async {
                        final pushService = PushNotificationsService();
                        if (value) {
                          await pushService.enableNotifications(user.uid);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Notifiche attivate!')));
                          }
                        } else {
                          await pushService.disableNotifications(user.uid);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Notifiche disattivate!')));
                          }
                        }
                      },
                    );
                  }
                ),
                
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.security, color: Colors.indigo),
                  title: const Text('Privacy & Sicurezza'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/admin/privacy'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[800],
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.logout, size: 28, color: Colors.white),
              label: const Text('Esci dall\'Account', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              onPressed: () => ref.read(authNotifierProvider.notifier).logout(),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 32.0),
            child: Text('Versione 1.0.0 (Produzione)\nInfrastruttura: Flutter & Firebase', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}