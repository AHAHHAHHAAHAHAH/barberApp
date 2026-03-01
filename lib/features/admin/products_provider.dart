import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Stream in tempo reale della collezione 'products'
final productsStreamProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  return FirebaseFirestore.instance.collection('products')
      .orderBy('createdAt', descending: true)
      .snapshots().map((snapshot) {
    return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
  });
});

class ProductsService {
  final _db = FirebaseFirestore.instance;

  Future<void> addProduct(String name, double price, int stock, String description) async {
    await _db.collection('products').add({
      'name': name,
      'price': price,
      'stock': stock,
      'description': description,
      // Per ora usiamo un'immagine placeholder. Più avanti collegheremo Firebase Storage
      // per far scattare le foto direttamente dalla fotocamera del telefono.
      'imageUrl': 'https://via.placeholder.com/400x400.png?text=Foto+Prodotto',
      'active': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Funzione per aggiornare lo stock rapidamente (es. è arrivato un nuovo scatolone)
  Future<void> updateStock(String id, int newStock) async {
    await _db.collection('products').doc(id).update({'stock': newStock});
  }

  Future<void> deleteProduct(String id) async {
    await _db.collection('products').doc(id).delete();
  }
}

final productsServiceProvider = Provider((ref) => ProductsService());