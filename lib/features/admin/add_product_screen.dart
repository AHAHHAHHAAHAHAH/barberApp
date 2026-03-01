import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'products_provider.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _descController = TextEditingController();
  bool _isLoading = false;

  void _save() async {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty || _stockController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Compila nome, prezzo e stock!')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(productsServiceProvider).addProduct(
        _nameController.text.trim(),
        double.parse(_priceController.text.trim()),
        int.parse(_stockController.text.trim()),
        _descController.text.trim(),
      );
      if (mounted) context.pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Errore: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuovo Prodotto')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Placeholder per il bottone della fotocamera (Lo implementeremo con Firebase Storage)
            Container(
              height: 150,
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.teal, width: 2, style: BorderStyle.solid),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.camera_alt, size: 48, color: Colors.teal),
                  SizedBox(height: 8),
                  Text('Carica Foto (Presto disponibile)'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nome (es. Cera Opaca Reuzel)')),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(controller: _priceController, decoration: const InputDecoration(labelText: 'Prezzo (€)', prefixText: '€ '), keyboardType: TextInputType.number),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(controller: _stockController, decoration: const InputDecoration(labelText: 'Quantità in Stock'), keyboardType: TextInputType.number),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(controller: _descController, decoration: const InputDecoration(labelText: 'Descrizione (es. Fissaggio forte, effetto opaco)'), maxLines: 4),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _save,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: Colors.teal),
              child: _isLoading ? const CircularProgressIndicator() : const Text('Salva nel Magazzino', style: TextStyle(color: Colors.white, fontSize: 16)),
            )
          ],
        ),
      ),
    );
  }
}