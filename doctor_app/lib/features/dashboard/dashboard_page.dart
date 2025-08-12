import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../patients/providers/patient_providers.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patients = ref.watch(allPatientsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Doctor Dashboard')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Quick Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                FilledButton.icon(
                  onPressed: () => context.push('/appointments'),
                  icon: const Icon(Icons.event),
                  label: const Text('View Appointments'),
                ),
              ],
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text('Patients', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: ListView.separated(
              itemBuilder: (context, index) {
                final p = patients[index];
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                  title: Text(p.fullName),
                  subtitle: Text('DOB: ' + p.dateOfBirth.toString().split(' ').first),
                  trailing: IconButton(
                    icon: const Icon(Icons.description_outlined),
                    onPressed: () => context.push('/patient/${p.id}'),
                    tooltip: 'Open profile',
                  ),
                );
              },
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemCount: patients.length,
            ),
          ),
        ],
      ),
    );
  }
}