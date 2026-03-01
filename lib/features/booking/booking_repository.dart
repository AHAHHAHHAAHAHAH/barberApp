import 'package:cloud_firestore/cloud_firestore.dart';

class BookingRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> bookSlotAtomically({
    required String barberId,
    required String date, // Formato YYYY-MM-DD
    required String slotId, // L'ID del documento slot (es. "10:00")
    required String userId,
    required String serviceId,
    required double price,
  }) async {
    
    final slotRef = _firestore
        .collection('slots')
        .doc(barberId)
        .collection(date)
        .doc(slotId);
        
    final bookingRef = _firestore.collection('bookings').doc();

    try {
      await _firestore.runTransaction((transaction) async {
        // 1. Legge lo slot ATTUALE (blocco in lettura per la transazione)
        DocumentSnapshot slotSnapshot = await transaction.get(slotRef);

        if (!slotSnapshot.exists) {
          throw Exception("Lo slot non esiste.");
        }

        Map<String, dynamic> slotData = slotSnapshot.data() as Map<String, dynamic>;

        // 2. Controllo vitale: è ancora disponibile?
        if (slotData['status'] != 'available') {
          throw Exception("Spiacenti, questo slot è appena stato prenotato da un altro cliente.");
        }

        // 3. Prepara i dati della nuova prenotazione
        Map<String, dynamic> newBooking = {
          'id': bookingRef.id,
          'userId': userId,
          'barberId': barberId,
          'serviceId': serviceId,
          'date': date,
          'startTime': slotData['startTime'],
          'endTime': slotData['endTime'],
          'status': 'confirmed',
          'totalPrice': price,
          'createdAt': FieldValue.serverTimestamp(),
        };

        // 4. Esegue le scritture in modo atomico
        // A. Cambia lo stato dello slot
        transaction.update(slotRef, {
          'status': 'booked',
          'bookingId': bookingRef.id,
        });

        // B. Crea il documento della prenotazione
        transaction.set(bookingRef, newBooking);
      });
      
      print("Prenotazione completata con successo!");

    } catch (e) {
      // Gestione dell'errore (da mostrare nella UI con uno SnackBar)
      print("Transazione fallita: $e");
      rethrow; 
    }
  }
}