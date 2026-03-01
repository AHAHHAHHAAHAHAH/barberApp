import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'agenda_provider.dart';

class AdminAgendaScreen extends ConsumerWidget {
  const AdminAgendaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final bookingsAsync = ref.watch(dailyBookingsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agenda Appuntamenti'),
        backgroundColor: Colors.indigo,
      ),
      body: Column(
        children: [
          // Selettore della Data
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            color: Colors.indigo.withOpacity(0.1),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left, size: 32),
                  onPressed: () {
                    ref.read(selectedDateProvider.notifier).state = selectedDate.subtract(const Duration(days: 1));
                  },
                ),
                InkWell(
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2023),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      ref.read(selectedDateProvider.notifier).state = picked;
                    }
                  },
                  child: Text(
                    DateFormat('EEEE, d MMMM yyyy', 'it_IT').format(selectedDate).toUpperCase(),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right, size: 32),
                  onPressed: () {
                    ref.read(selectedDateProvider.notifier).state = selectedDate.add(const Duration(days: 1));
                  },
                ),
              ],
            ),
          ),
          
          // Lista degli Appuntamenti
          Expanded(
            child: bookingsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Errore: $err')),
              data: (bookings) {
                // Filtriamo solo quelli non cancellati
                final activeBookings = bookings.where((b) => b['status'] != 'cancelled').toList();

                if (activeBookings.isEmpty) {
                  return const Center(
                    child: Text('Nessun appuntamento per questa data.', style: TextStyle(fontSize: 16, color: Colors.grey)),
                  );
                }

                return ListView.builder(
                  itemCount: activeBookings.length,
                  itemBuilder: (context, index) {
                    final booking = activeBookings[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.indigo.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            booking['startTime'], // Es. "10:30"
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.indigoAccent),
                          ),
                        ),
                        title: Text('Servizio ID: ${booking['serviceId']}'), // Presto uniremo i dati per mostrare il nome vero!
                        subtitle: Text('Cliente ID: ${booking['userId']}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.cancel, color: Colors.redAccent),
                          tooltip: 'Annulla Appuntamento',
                          onPressed: () async {
                            // TODO: Aggiungere conferma
                            await ref.read(agendaServiceProvider).cancelBooking(
                              booking['id'], 
                              booking['barberId'] ?? 'default_barber', 
                              booking['date'], 
                              booking['startTime']
                            );
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}