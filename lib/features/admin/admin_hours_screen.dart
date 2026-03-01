import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'settings_provider.dart';

class AdminHoursScreen extends ConsumerWidget {
  const AdminHoursScreen({super.key});

  // Mappa statica dei giorni per la UI
  final List<Map<String, String>> _days = const [
    {'id': 'monday', 'label': 'Lunedì'},
    {'id': 'tuesday', 'label': 'Martedì'},
    {'id': 'wednesday', 'label': 'Mercoledì'},
    {'id': 'thursday', 'label': 'Giovedì'},
    {'id': 'friday', 'label': 'Venerdì'},
    {'id': 'saturday', 'label': 'Sabato'},
    {'id': 'sunday', 'label': 'Domenica'},
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(salonSettingsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Orari di Apertura')),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Errore: $err')),
        data: (settings) {
          final workingHours = settings['workingHours'] as Map<String, dynamic>? ?? {};

          return ListView.builder(
            itemCount: _days.length,
            itemBuilder: (context, index) {
              final dayId = _days[index]['id']!;
              final dayLabel = _days[index]['label']!;
              
              // Leggiamo i dati di Firestore per questo giorno, o usiamo dei default
              final dayData = workingHours[dayId] as Map<String, dynamic>? ?? {
                'isOpen': false,
                'open': '09:00',
                'close': '19:00'
              };

              final isOpen = dayData['isOpen'] as bool;
              final openTime = dayData['open'] as String;
              final closeTime = dayData['close'] as String;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(dayLabel, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Switch(
                            value: isOpen,
                            activeColor: Colors.amber,
                            onChanged: (value) {
                              ref.read(settingsServiceProvider).updateDayHours(dayId, value, openTime, closeTime);
                            },
                          ),
                        ],
                      ),
                      if (isOpen) ...[
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _TimeSelector(
                              label: 'Apertura',
                              time: openTime,
                              onTimeSelected: (newTime) => ref.read(settingsServiceProvider).updateDayHours(dayId, isOpen, newTime, closeTime),
                            ),
                            const Text('-', style: TextStyle(fontSize: 24)),
                            _TimeSelector(
                              label: 'Chiusura',
                              time: closeTime,
                              onTimeSelected: (newTime) => ref.read(settingsServiceProvider).updateDayHours(dayId, isOpen, openTime, newTime),
                            ),
                          ],
                        )
                      ] else
                        const Padding(
                          padding: EdgeInsets.only(top: 8.0),
                          child: Align(alignment: Alignment.centerLeft, child: Text('Chiuso', style: TextStyle(color: Colors.redAccent))),
                        )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// Un widget personalizzato per selezionare l'ora in modo pulito
class _TimeSelector extends StatelessWidget {
  final String label;
  final String time;
  final Function(String) onTimeSelected;

  const _TimeSelector({required this.label, required this.time, required this.onTimeSelected});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final initialTime = TimeOfDay(
          hour: int.parse(time.split(':')[0]), 
          minute: int.parse(time.split(':')[1])
        );
        final picked = await showTimePicker(context: context, initialTime: initialTime);
        
        if (picked != null) {
          // Formattiamo per assicurarci di avere sempre "HH:mm" (es. 09:00)
          final formattedTime = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
          onTimeSelected(formattedTime);
        }
      },
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amber.withOpacity(0.5)),
            ),
            child: Text(time, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}