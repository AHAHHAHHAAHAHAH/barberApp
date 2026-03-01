import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Stream in tempo reale della collezione 'services'
final servicesStreamProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  return FirebaseFirestore.instance.collection('services').snapshots().map((snapshot) {
    return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
  });
});

class ServicesService {
  final _db = FirebaseFirestore.instance;

  Future<void> addService(String name, double price, int durationMinutes, String description) async {
    await _db.collection('services').add({
      'name': name,
      'price': price,
      'durationMinutes': durationMinutes, // FONDAMENTALE per calcolare gli slot!
      'description': description,
      'active': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteService(String id) async {
    await _db.collection('services').doc(id).delete();
  }
}

final servicesServiceProvider = Provider((ref) => ServicesService());