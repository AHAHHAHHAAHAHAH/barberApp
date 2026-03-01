import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

final statisticsProvider = StreamProvider<Map<String, dynamic>>((ref) {
  final now = DateTime.now();
  final todayStr = DateFormat('yyyy-MM-dd').format(now);
  final thisMonthPrefix = DateFormat('yyyy-MM').format(now); // es. "2026-03"

  return FirebaseFirestore.instance.collection('bookings')
      .where('status', isNotEqualTo: 'cancelled') // Escludiamo i cancellati
      .snapshots()
      .map((snapshot) {
        
    double todayRevenue = 0.0;
    int todayAppointments = 0;
    double monthRevenue = 0.0;
    int monthAppointments = 0;

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final date = data['date'] as String;
      final price = (data['totalPrice'] ?? 0).toDouble();

      // Calcolo del mese
      if (date.startsWith(thisMonthPrefix)) {
        monthAppointments++;
        monthRevenue += price;
      }
      // Calcolo di oggi
      if (date == todayStr) {
        todayAppointments++;
        todayRevenue += price;
      }
    }

    return {
      'todayRevenue': todayRevenue,
      'todayAppointments': todayAppointments,
      'monthRevenue': monthRevenue,
      'monthAppointments': monthAppointments,
    };
  });
});