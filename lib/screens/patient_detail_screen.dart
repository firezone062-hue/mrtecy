import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:doctor_app/providers/patient_provider.dart';
import 'package:doctor_app/models/patient.dart';
import 'package:doctor_app/theme/app_theme.dart';

class PatientDetailScreen extends StatefulWidget {
  final String patientId;

  const PatientDetailScreen({
    super.key,
    required this.patientId,
  });

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PatientProvider>(
      builder: (context, patientProvider, child) {
        final patient = patientProvider.getPatientById(widget.patientId);

        if (patient == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Patient Not Found')),
            body: const Center(
              child: Text('Patient not found'),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(patient.fullName),
            actions: [
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      // TODO: Edit patient
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Edit patient functionality coming soon')),
                      );
                      break;
                    case 'prescription':
                      context.go('/prescription/${patient.id}');
                      break;
                    case 'appointment':
                      // TODO: Schedule appointment
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Schedule appointment functionality coming soon')),
                      );
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      leading: Icon(Icons.edit),
                      title: Text('Edit Patient'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'prescription',
                    child: ListTile(
                      leading: Icon(Icons.description),
                      title: Text('New Prescription'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'appointment',
                    child: ListTile(
                      leading: Icon(Icons.calendar_today),
                      title: Text('Schedule Appointment'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Overview', icon: Icon(Icons.person)),
                Tab(text: 'History', icon: Icon(Icons.history)),
                Tab(text: 'Medications', icon: Icon(Icons.medication)),
                Tab(text: 'Notes', icon: Icon(Icons.note)),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildOverviewTab(patient),
              _buildHistoryTab(patient, patientProvider),
              _buildMedicationsTab(patient, patientProvider),
              _buildNotesTab(patient),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOverviewTab(Patient patient) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Patient Header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
                    child: Text(
                      patient.fullName.split(' ').map((e) => e[0]).take(2).join(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          patient.fullName,
                          style: AppTheme.headingLarge.copyWith(fontSize: 20),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${patient.age} years old • ${patient.gender}',
                          style: AppTheme.bodyMedium.copyWith(color: AppTheme.neutralGray),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.errorRed.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Blood Type: ${patient.bloodType}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.errorRed,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Contact Information
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Contact Information', style: AppTheme.headingMedium),
                  const SizedBox(height: 12),
                  _buildInfoRow(Icons.phone, 'Phone', patient.phoneNumber),
                  _buildInfoRow(Icons.email, 'Email', patient.email),
                  _buildInfoRow(Icons.location_on, 'Address', patient.address),
                  _buildInfoRow(Icons.contact_emergency, 'Emergency Contact', patient.emergencyContact),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Allergies
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Allergies', style: AppTheme.headingMedium),
                      IconButton(
                        icon: const Icon(Icons.add, size: 20),
                        onPressed: () => _showAddAllergyDialog(patient.id),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (patient.allergies.isEmpty)
                    Text(
                      'No known allergies',
                      style: AppTheme.bodyMedium.copyWith(color: AppTheme.neutralGray),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: patient.allergies.map((allergy) {
                        return Chip(
                          label: Text(allergy),
                          backgroundColor: AppTheme.warningOrange.withOpacity(0.1),
                          deleteIcon: const Icon(Icons.close, size: 16),
                          onDeleted: () => _removeAllergy(patient.id, allergy),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Quick Stats
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Conditions',
                  patient.medicalHistory.length.toString(),
                  Icons.medical_information,
                  AppTheme.primaryBlue,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatCard(
                  'Medications',
                  patient.currentMedications.length.toString(),
                  Icons.medication,
                  AppTheme.medicalGreen,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatCard(
                  'Allergies',
                  patient.allergies.length.toString(),
                  Icons.warning,
                  AppTheme.warningOrange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryTab(Patient patient, PatientProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Medical History', style: AppTheme.headingMedium),
              ElevatedButton.icon(
                onPressed: () => _showAddHistoryDialog(patient.id),
                icon: const Icon(Icons.add, size: 20),
                label: const Text('Add Record'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (patient.medicalHistory.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.medical_information_outlined,
                        size: 48,
                        color: AppTheme.neutralGray.withOpacity(0.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No medical history recorded',
                        style: AppTheme.bodyLarge.copyWith(color: AppTheme.neutralGray),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: patient.medicalHistory.length,
              itemBuilder: (context, index) {
                final history = patient.medicalHistory[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                history.condition,
                                style: AppTheme.headingMedium.copyWith(fontSize: 16),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusColor(history.status).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                history.status,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: _getStatusColor(history.status),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          history.description,
                          style: AppTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.calendar_today, size: 16, color: AppTheme.neutralGray),
                            const SizedBox(width: 4),
                            Text(
                              'Diagnosed: ${DateFormat('MMM dd, yyyy').format(history.diagnosisDate)}',
                              style: AppTheme.bodyMedium.copyWith(color: AppTheme.neutralGray),
                            ),
                            const SizedBox(width: 16),
                            Icon(Icons.flag, size: 16, color: _getSeverityColor(history.severity)),
                            const SizedBox(width: 4),
                            Text(
                              history.severity,
                              style: AppTheme.bodyMedium.copyWith(color: _getSeverityColor(history.severity)),
                            ),
                          ],
                        ),
                        if (history.treatment != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.medicalGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.medical_services, size: 16, color: AppTheme.medicalGreen),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Treatment: ${history.treatment}',
                                    style: AppTheme.bodyMedium.copyWith(color: AppTheme.medicalGreen),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildMedicationsTab(Patient patient, PatientProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Current Medications', style: AppTheme.headingMedium),
              ElevatedButton.icon(
                onPressed: () => _showAddMedicationDialog(patient.id),
                icon: const Icon(Icons.add, size: 20),
                label: const Text('Add Medication'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (patient.currentMedications.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.medication_outlined,
                        size: 48,
                        color: AppTheme.neutralGray.withOpacity(0.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No current medications',
                        style: AppTheme.bodyLarge.copyWith(color: AppTheme.neutralGray),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: patient.currentMedications.length,
              itemBuilder: (context, index) {
                final medication = patient.currentMedications[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.medication, color: AppTheme.medicalGreen),
                    title: Text(medication, style: AppTheme.bodyLarge),
                    trailing: IconButton(
                      icon: const Icon(Icons.remove_circle, color: AppTheme.errorRed),
                      onPressed: () => _removeMedication(patient.id, medication),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildNotesTab(Patient patient) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Clinical Notes', style: AppTheme.headingMedium),
              ElevatedButton.icon(
                onPressed: () {
                  // TODO: Add clinical note
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Add clinical note functionality coming soon')),
                  );
                },
                icon: const Icon(Icons.add, size: 20),
                label: const Text('Add Note'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.note_outlined,
                      size: 48,
                      color: AppTheme.neutralGray.withOpacity(0.5),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No clinical notes yet',
                      style: AppTheme.bodyLarge.copyWith(color: AppTheme.neutralGray),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.neutralGray),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: AppTheme.bodyMedium.copyWith(
                fontWeight: FontWeight.w500,
                color: AppTheme.neutralGray,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: AppTheme.bodyMedium),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: AppTheme.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return AppTheme.warningOrange;
      case 'resolved':
        return AppTheme.medicalGreen;
      case 'chronic':
        return AppTheme.errorRed;
      default:
        return AppTheme.neutralGray;
    }
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'mild':
        return AppTheme.medicalGreen;
      case 'moderate':
        return AppTheme.warningOrange;
      case 'severe':
        return AppTheme.errorRed;
      default:
        return AppTheme.neutralGray;
    }
  }

  void _showAddAllergyDialog(String patientId) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Allergy'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Allergy',
            hintText: 'Enter allergy name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await context.read<PatientProvider>().addAllergy(patientId, controller.text);
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _removeAllergy(String patientId, String allergy) {
    context.read<PatientProvider>().removeAllergy(patientId, allergy);
  }

  void _showAddMedicationDialog(String patientId) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Medication'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Medication',
            hintText: 'Enter medication name and dosage',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await context.read<PatientProvider>().addMedication(patientId, controller.text);
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _removeMedication(String patientId, String medication) {
    context.read<PatientProvider>().removeMedication(patientId, medication);
  }

  void _showAddHistoryDialog(String patientId) {
    // TODO: Implement comprehensive medical history dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Add medical history functionality coming soon')),
    );
  }
}