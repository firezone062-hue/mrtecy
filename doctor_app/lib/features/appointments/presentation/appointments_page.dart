import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../patients/providers/patient_providers.dart';
import '../models/appointment.dart';
import '../providers/appointment_providers.dart';

class AppointmentsPage extends ConsumerWidget {
  const AppointmentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(selectedCalendarViewProvider);
    final date = ref.watch(selectedDateProvider);
    final appointments = ref.watch(appointmentsForViewProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Appointments')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'day', label: Text('Day')),
                    ButtonSegment(value: 'week', label: Text('Week')),
                    ButtonSegment(value: 'month', label: Text('Month')),
                  ],
                  selected: {view},
                  onSelectionChanged: (s) => ref.read(selectedCalendarViewProvider.notifier).state = s.first,
                ),
                const SizedBox(width: 12),
                FilledButton.tonal(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      ref.read(selectedDateProvider.notifier).state = picked;
                    }
                  },
                  child: Text(DateFormat.yMMMd().format(date)),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              itemBuilder: (context, index) {
                final a = appointments[index];
                final patient = ref.read(patientByIdProvider(a.patientId));
                final icon = a.type == ConsultationType.online ? Icons.videocam_outlined : Icons.local_hospital_outlined;
                final color = a.type == ConsultationType.online ? Colors.blue : Colors.green;
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Color.alphaBlend(color.withAlpha(40), Colors.transparent),
                    child: Icon(icon, color: color),
                  ),
                  title: Text(patient?.fullName ?? 'Unknown patient'),
                  subtitle: Text('${DateFormat.jm().format(a.start)} - ${DateFormat.jm().format(a.end)}'),
                  trailing: Text(a.type == ConsultationType.online ? 'Online' : 'Offline'),
                  onTap: () => context.push('/patient/${a.patientId}'),
                );
              },
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemCount: appointments.length,
            ),
          ),
        ],
      ),
    );
  }
}