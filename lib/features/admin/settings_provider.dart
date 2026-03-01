import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Ascolta in tempo reale il documento "salon" nella collezione "settings"
final salonSettingsStreamProvider = StreamProvider<Map<String, dynamic>>((ref) {
  return FirebaseFirestore.instance.collection('settings').doc('salon').snapshots().map((doc) {
    if (doc.exists && doc.data() != null) {
      return doc.data() as Map<String, dynamic>;
    }
    return {}; // Ritorna mappa vuota se non esiste ancora
  });
});

class SettingsService {
  final _db = FirebaseFirestore.instance;

  // Aggiorna o crea gli orari per un giorno specifico
  Future<void> updateDayHours(String dayId, bool isOpen, String openTime, String closeTime) async {
    await _db.collection('settings').doc('salon').set({
      'workingHours': {
        dayId: {
          'isOpen': isOpen,
          'open': openTime,
          'close': closeTime,
        }
      }
    }, SetOptions(merge: true)); // merge: true aggiorna solo questo giorno senza cancellare gli altri!
  }
}

final settingsServiceProvider = Provider((ref) => SettingsService());