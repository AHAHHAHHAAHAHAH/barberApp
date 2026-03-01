import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'services_provider.dart';

class AdminServicesScreen extends ConsumerWidget {
  const AdminServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesAsyncValue = ref.watch(servicesStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Gestione Servizi')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/admin/services/add'),
        label: const Text('Aggiungi Servizio'),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.amber[700],
      ),
      body: servicesAsyncValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Errore: $err')),
        data: (services) {
          if (services.isEmpty) {
            return const Center(child: Text('Nessun servizio aggiunto. Clicca su + per iniziare.'));
          }
          return ListView.builder(
            itemCount: services.length,
            itemBuilder: (context, index) {
              final service = services[index];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.cut)),
                title: Text(service['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Durata: ${service['durationMinutes']} min - Prezzo: €${service['price']}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () async {
                    await ref.read(servicesServiceProvider).deleteService(service['id']);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}