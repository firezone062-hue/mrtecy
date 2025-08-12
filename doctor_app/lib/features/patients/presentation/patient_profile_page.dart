import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../providers/patient_providers.dart';

class PatientProfilePage extends ConsumerWidget {
  const PatientProfilePage({super.key, required this.patientId});

  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patient = ref.watch(patientByIdProvider(patientId));
    final notes = ref.watch(notesForPatientProvider(patientId));
    final labs = ref.watch(labReportsForPatientProvider(patientId));
    final prescriptions = ref.watch(prescriptionsForPatientProvider(patientId));

    if (patient == null) {
      return const Scaffold(body: Center(child: Text('Patient not found')));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(patient.fullName),
        actions: [
          IconButton(
            tooltip: 'New prescription',
            onPressed: () => context.push('/prescription/$patientId'),
            icon: const Icon(Icons.receipt_long_outlined),
          ),
          IconButton(
            tooltip: 'Add note',
            onPressed: () => context.push('/notes/$patientId'),
            icon: const Icon(Icons.note_add_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text('DOB: ${DateFormat.yMMMd().format(patient.dateOfBirth)}')),
              if (patient.allergies.isNotEmpty) Chip(label: Text('Allergies: ${patient.allergies.join(', ')}')),
              if (patient.conditions.isNotEmpty) Chip(label: Text('Conditions: ${patient.conditions.join(', ')}')),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Past Prescriptions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (prescriptions.isEmpty)
            const Text('No prescriptions yet')
          else
            ...prescriptions.map((p) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.medication_outlined),
                    title: Text(DateFormat.yMMMd().format(p.date)),
                    subtitle: Text(p.items.map((e) => e.drugName).join(', ')),
                  ),
                )),
          const SizedBox(height: 16),
          const Text('Lab Reports', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (labs.isEmpty)
            const Text('No lab reports')
          else
            ...labs.map((r) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.biotech_outlined),
                    title: Text(r.title),
                    subtitle: Text('${DateFormat.yMMMd().format(r.date)} • ${r.summary}'),
                  ),
                )),
          const SizedBox(height: 16),
          const Text('Clinical Notes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (notes.isEmpty)
            const Text('No notes yet')
          else
            ...notes.map((n) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.notes_outlined),
                    title: Text(DateFormat.yMMMd().add_jm().format(n.createdAt)),
                    subtitle: Text(n.text),
                    trailing: Text(n.author),
                  ),
                )),
        ],
      ),
    );
  }
}