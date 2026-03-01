import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'services_provider.dart';

class AddServiceScreen extends ConsumerStatefulWidget {
  const AddServiceScreen({super.key});

  @override
  ConsumerState<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends ConsumerState<AddServiceScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _durationController = TextEditingController();
  final _descController = TextEditingController();
  bool _isLoading = false;

  void _save() async {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty || _durationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Compila tutti i campi base!')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(servicesServiceProvider).addService(
        _nameController.text.trim(),
        double.parse(_priceController.text.trim()),
        int.parse(_durationController.text.trim()),
        _descController.text.trim(),
      );
      if (mounted) context.pop(); // Torna indietro alla lista!
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Errore: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuovo Servizio')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nome Servizio (es. Taglio Sfumato)')),
            const SizedBox(height: 16),
            TextField(controller: _priceController, decoration: const InputDecoration(labelText: 'Prezzo (€)', prefixText: '€ '), keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            TextField(
              controller: _durationController, 
              decoration: const InputDecoration(labelText: 'Durata in Minuti (Fondamentale per gli slot!)', helperText: 'Es: 30 o 45'), 
              keyboardType: TextInputType.number
            ),
            const SizedBox(height: 16),
            TextField(controller: _descController, decoration: const InputDecoration(labelText: 'Descrizione Breve'), maxLines: 3),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _save,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: Colors.amber[700]),
              child: _isLoading ? const CircularProgressIndicator() : const Text('Salva Servizio', style: TextStyle(color: Colors.white, fontSize: 16)),
            )
          ],
        ),
      ),
    );
  }
}