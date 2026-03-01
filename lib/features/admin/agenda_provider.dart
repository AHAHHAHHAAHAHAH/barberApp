import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

// Provider per tenere traccia del giorno attualmente selezionato nell'agenda
final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

// Stream che ascolta le prenotazioni solo per la data selezionata
final dailyBookingsStreamProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final selectedDate = ref.watch(selectedDateProvider);
  
  // Formattiamo la data in YYYY-MM-DD per farla combaciare con Firestore
  final dateString = DateFormat('yyyy-MM-dd').format(selectedDate);

  return FirebaseFirestore.instance
      .collection('bookings')
      .where('date', isEqualTo: dateString)
      .orderBy('startTime') // Ordina dal mattino alla sera
      .snapshots()
      .map((snapshot) {
        return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
      });
});

class AgendaService {
  final _db = FirebaseFirestore.instance;

  // Funzione per cancellare/annullare un appuntamento
  Future<void> cancelBooking(String bookingId, String barberId, String date, String startTime) async {
    // Usiamo un batch per cancellare la prenotazione E liberare lo slot contemporaneamente
    WriteBatch batch = _db.batch();

    DocumentReference bookingRef = _db.collection('bookings').doc(bookingId);
    DocumentReference slotRef = _db.collection('slots').doc(barberId).collection(date).doc(startTime);

    batch.update(bookingRef, {'status': 'cancelled'});
    batch.update(slotRef, {
      'status': 'available',
      'bookingId': null,
    });

    await batch.commit();
  }
}

final agendaServiceProvider = Provider((ref) => AgendaService());