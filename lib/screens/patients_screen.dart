import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:doctor_app/providers/patient_provider.dart';
import 'package:doctor_app/theme/app_theme.dart';
import 'package:doctor_app/widgets/patient_card.dart';

class PatientsScreen extends StatefulWidget {
  const PatientsScreen({super.key});

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patients'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<PatientProvider>().refreshPatients();
            },
          ),
        ],
      ),
      body: Consumer<PatientProvider>(
        builder: (context, patientProvider, child) {
          return Column(
            children: [
              // Search Bar
              _buildSearchBar(patientProvider),
              
              // Patient Stats
              _buildPatientStats(patientProvider),
              
              // Patients List
              Expanded(
                child: _buildPatientsList(patientProvider),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Add new patient
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Add patient functionality coming soon')),
          );
        },
        child: const Icon(Icons.person_add),
      ),
    );
  }

  Widget _buildSearchBar(PatientProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search patients by name, email, or phone...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: provider.searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    provider.setSearchQuery('');
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onChanged: (value) {
          provider.setSearchQuery(value);
        },
      ),
    );
  }

  Widget _buildPatientStats(PatientProvider provider) {
    final totalPatients = provider.patients.length;
    final patientsWithActiveConditions = provider.getPatientsWithActiveConditions().length;
    final recentPatients = provider.getRecentPatients().length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Text(
                      totalPatients.toString(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                    const Text(
                      'Total Patients',
                      style: AppTheme.caption,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Text(
                      patientsWithActiveConditions.toString(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.warningOrange,
                      ),
                    ),
                    const Text(
                      'Active Conditions',
                      style: AppTheme.caption,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Text(
                      recentPatients.toString(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.medicalGreen,
                      ),
                    ),
                    const Text(
                      'Recent',
                      style: AppTheme.caption,
                      textAlign: TextAlign.center,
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

  Widget _buildPatientsList(PatientProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final patients = provider.filteredPatients;

    if (patients.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              provider.searchQuery.isNotEmpty ? Icons.search_off : Icons.people_outline,
              size: 64,
              color: AppTheme.neutralGray.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              provider.searchQuery.isNotEmpty ? 'No patients found' : 'No patients yet',
              style: AppTheme.headingMedium.copyWith(
                color: AppTheme.neutralGray,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              provider.searchQuery.isNotEmpty
                  ? 'Try adjusting your search criteria'
                  : 'Add your first patient to get started',
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.neutralGray,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await provider.refreshPatients();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: patients.length,
        itemBuilder: (context, index) {
          final patient = patients[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: PatientCard(
              patient: patient,
              onTap: () {
                context.go('/patient/${patient.id}');
              },
            ),
          );
        },
      ),
    );
  }
}