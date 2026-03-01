import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final barbersStreamProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  return FirebaseFirestore.instance.collection('barbers').snapshots().map(
    (snap) => snap.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList()
  );
});

class AdminBarbersScreen extends ConsumerWidget {
  const AdminBarbersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final barbersAsync = ref.watch(barbersStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Gestione Staff')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddBarberDialog(context),
        child: const Icon(Icons.person_add),
      ),
      body: barbersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Errore: $err')),
        data: (barbers) {
          if (barbers.isEmpty) return const Center(child: Text('Nessun barbiere nel team. Aggiungine uno.'));
          return ListView.builder(
            itemCount: barbers.length,
            itemBuilder: (context, index) {
              final b = barbers[index];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(b['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(b['role'] ?? 'Barbiere'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => FirebaseFirestore.instance.collection('barbers').doc(b['id']).delete(),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showAddBarberDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final roleCtrl = TextEditingController(text: 'Senior Barber');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Aggiungi Barbiere'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nome')),
            const SizedBox(height: 8),
            TextField(controller: roleCtrl, decoration: const InputDecoration(labelText: 'Ruolo')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annulla')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isNotEmpty) {
                await FirebaseFirestore.instance.collection('barbers').add({
                  'name': nameCtrl.text.trim(),
                  'role': roleCtrl.text.trim(),
                  'active': true,
                });
                if(ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Salva'),
          )
        ],
      ),
    );
  }
}