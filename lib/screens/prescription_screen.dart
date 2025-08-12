import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:signature/signature.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:doctor_app/providers/prescription_provider.dart';
import 'package:doctor_app/providers/patient_provider.dart';
import 'package:doctor_app/providers/auth_provider.dart';
import 'package:doctor_app/models/prescription.dart';
import 'package:doctor_app/theme/app_theme.dart';

class PrescriptionScreen extends StatefulWidget {
  final String patientId;

  const PrescriptionScreen({
    super.key,
    required this.patientId,
  });

  @override
  State<PrescriptionScreen> createState() => _PrescriptionScreenState();
}

class _PrescriptionScreenState extends State<PrescriptionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<PrescriptionItem> _medications = [];
  final List<LabTest> _labTests = [];
  final TextEditingController _notesController = TextEditingController();
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 2,
    penColor: AppTheme.primaryBlue,
  );
  
  String _prescriptionStatus = 'Draft';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _notesController.dispose();
    _signatureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<PatientProvider, PrescriptionProvider, AuthProvider>(
      builder: (context, patientProvider, prescriptionProvider, authProvider, child) {
        final patient = patientProvider.getPatientById(widget.patientId);

        if (patient == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Patient Not Found')),
            body: const Center(child: Text('Patient not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('Prescription for ${patient.fullName}'),
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Medications', icon: Icon(Icons.medication)),
                Tab(text: 'Lab Tests', icon: Icon(Icons.science)),
                Tab(text: 'Review & Sign', icon: Icon(Icons.assignment)),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildMedicationsTab(prescriptionProvider),
              _buildLabTestsTab(),
              _buildReviewTab(patient, authProvider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMedicationsTab(PrescriptionProvider prescriptionProvider) {
    return Column(
      children: [
        // Drug Search
        Container(
          padding: const EdgeInsets.all(16),
          child: TypeAheadField<Drug>(
            builder: (context, controller, focusNode) {
              return TextField(
                controller: controller,
                focusNode: focusNode,
                decoration: const InputDecoration(
                  labelText: 'Search Medications',
                  hintText: 'Type drug name, generic name, or category...',
                  prefixIcon: Icon(Icons.search),
                ),
              );
            },
            suggestionsCallback: (pattern) {
              return prescriptionProvider.searchDrugs(pattern);
            },
            itemBuilder: (context, drug) {
              return ListTile(
                title: Text(drug.name),
                subtitle: Text('${drug.genericName} • ${drug.category}'),
                trailing: drug.price != null 
                    ? Text('\$${drug.price!.toStringAsFixed(2)}')
                    : null,
              );
            },
            onSelected: (drug) {
              _showAddMedicationDialog(drug);
            },
          ),
        ),

        // Drug Categories
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: prescriptionProvider.getDrugCategories().map((category) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(category),
                  onSelected: (selected) {
                    _showCategoryDrugs(category, prescriptionProvider);
                  },
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 16),

        // Current Medications List
        Expanded(
          child: _medications.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.medication_outlined,
                        size: 64,
                        color: AppTheme.neutralGray.withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No medications added yet',
                        style: AppTheme.headingMedium,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Search and add medications above',
                        style: AppTheme.bodyMedium,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _medications.length,
                  itemBuilder: (context, index) {
                    final medication = _medications[index];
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
                                    medication.drugName,
                                    style: AppTheme.headingMedium.copyWith(fontSize: 16),
                                  ),
                                ),
                                PopupMenuButton(
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'remove',
                                      child: Text('Remove'),
                                    ),
                                  ],
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _editMedication(index);
                                    } else if (value == 'remove') {
                                      _removeMedication(index);
                                    }
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _buildMedicationDetail('Dosage', medication.dosage),
                                const SizedBox(width: 16),
                                _buildMedicationDetail('Frequency', medication.frequency),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _buildMedicationDetail('Duration', '${medication.duration} days'),
                                const SizedBox(width: 16),
                                _buildMedicationDetail('Quantity', '${medication.quantity}'),
                              ],
                            ),
                            if (medication.instructions.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryBlue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.info, size: 16, color: AppTheme.primaryBlue),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        medication.instructions,
                                        style: AppTheme.bodyMedium.copyWith(color: AppTheme.primaryBlue),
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
        ),

        // Drug Interactions Warning
        if (_medications.isNotEmpty) ...[
          Consumer<PrescriptionProvider>(
            builder: (context, provider, child) {
              final interactions = provider.checkDrugInteractions(_medications);
              if (interactions.isEmpty) return const SizedBox.shrink();

              return Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.warningOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.warningOrange),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.warning, color: AppTheme.warningOrange),
                        SizedBox(width: 8),
                        Text(
                          'Drug Interactions',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.warningOrange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...interactions.map((interaction) => Text(
                      '• $interaction',
                      style: const TextStyle(color: AppTheme.warningOrange),
                    )),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildLabTestsTab() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Recommended Lab Tests', style: AppTheme.headingMedium),
              ElevatedButton.icon(
                onPressed: _showAddLabTestDialog,
                icon: const Icon(Icons.add, size: 20),
                label: const Text('Add Test'),
              ),
            ],
          ),
        ),

        // Auto-generated recommendations
        if (_medications.isNotEmpty) ...[
          Consumer<PrescriptionProvider>(
            builder: (context, provider, child) {
              final recommendedTests = provider.getRecommendedLabTests(_medications);
              if (recommendedTests.isEmpty) return const SizedBox.shrink();

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.medicalGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.medicalGreen),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.lightbulb, color: AppTheme.medicalGreen),
                        SizedBox(width: 8),
                        Text(
                          'Auto-Generated Recommendations',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.medicalGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...recommendedTests.map((test) => ListTile(
                      dense: true,
                      leading: const Icon(Icons.science, size: 16),
                      title: Text(test.testName),
                      subtitle: Text(test.reason ?? ''),
                      trailing: IconButton(
                        icon: const Icon(Icons.add_circle, color: AppTheme.medicalGreen),
                        onPressed: () {
                          setState(() {
                            _labTests.add(test);
                          });
                        },
                      ),
                    )),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
        ],

        Expanded(
          child: _labTests.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.science_outlined,
                        size: 64,
                        color: AppTheme.neutralGray.withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No lab tests added yet',
                        style: AppTheme.headingMedium,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _labTests.length,
                  itemBuilder: (context, index) {
                    final test = _labTests[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(
                          test.isUrgent ? Icons.priority_high : Icons.science,
                          color: test.isUrgent ? AppTheme.errorRed : AppTheme.medicalGreen,
                        ),
                        title: Text(test.testName),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Category: ${test.category}'),
                            if (test.reason != null) Text('Reason: ${test.reason}'),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.remove_circle, color: AppTheme.errorRed),
                          onPressed: () {
                            setState(() {
                              _labTests.removeAt(index);
                            });
                          },
                        ),
                        isThreeLine: test.reason != null,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildReviewTab(patient, AuthProvider authProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Prescription Summary
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Prescription Summary', style: AppTheme.headingMedium),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Patient: ${patient.fullName}', style: AppTheme.bodyLarge),
                            Text('Date: ${DateTime.now().toString().split(' ')[0]}', style: AppTheme.bodyMedium),
                            Text('Doctor: ${authProvider.doctorName}', style: AppTheme.bodyMedium),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.getPrescriptionStatusColor(_prescriptionStatus).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _prescriptionStatus,
                          style: TextStyle(
                            color: AppTheme.getPrescriptionStatusColor(_prescriptionStatus),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Medications Summary
          if (_medications.isNotEmpty) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Medications', style: AppTheme.headingMedium),
                    const SizedBox(height: 12),
                    ..._medications.map((med) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '• ${med.drugName} - ${med.dosage}, ${med.frequency} for ${med.duration} days',
                        style: AppTheme.bodyMedium,
                      ),
                    )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Lab Tests Summary
          if (_labTests.isNotEmpty) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Lab Tests', style: AppTheme.headingMedium),
                    const SizedBox(height: 12),
                    ..._labTests.map((test) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '• ${test.testName} (${test.category})',
                        style: AppTheme.bodyMedium,
                      ),
                    )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Notes
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Additional Notes', style: AppTheme.headingMedium),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Add any additional notes or instructions...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Digital Signature
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Digital Signature', style: AppTheme.headingMedium),
                  const SizedBox(height: 12),
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppTheme.neutralGray),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Signature(
                      controller: _signatureController,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          _signatureController.clear();
                        },
                        child: const Text('Clear'),
                      ),
                      const Spacer(),
                      if (_signatureController.isNotEmpty)
                        const Text(
                          'Signature captured',
                          style: TextStyle(color: AppTheme.medicalGreen),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _saveDraft,
                  child: const Text('Save as Draft'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _medications.isNotEmpty && _signatureController.isNotEmpty
                      ? _issuePrescription
                      : null,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Issue Prescription'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationDetail(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.caption.copyWith(fontWeight: FontWeight.w500),
        ),
        Text(value, style: AppTheme.bodyMedium),
      ],
    );
  }

  void _showAddMedicationDialog(Drug drug) {
    String selectedDosage = drug.dosages.isNotEmpty ? drug.dosages.first : '';
    String selectedFrequency = drug.frequencies.isNotEmpty ? drug.frequencies.first : 'Once daily';
    int duration = 7;
    int quantity = 30;
    String instructions = '';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Add ${drug.name}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedDosage.isNotEmpty ? selectedDosage : null,
                  decoration: const InputDecoration(labelText: 'Dosage'),
                  items: drug.dosages.map((dosage) => DropdownMenuItem(
                    value: dosage,
                    child: Text(dosage),
                  )).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedDosage = value ?? '';
                    });
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedFrequency,
                  decoration: const InputDecoration(labelText: 'Frequency'),
                  items: drug.frequencies.map((frequency) => DropdownMenuItem(
                    value: frequency,
                    child: Text(frequency),
                  )).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedFrequency = value ?? 'Once daily';
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: duration.toString(),
                  decoration: const InputDecoration(labelText: 'Duration (days)'),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    duration = int.tryParse(value) ?? 7;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: quantity.toString(),
                  decoration: const InputDecoration(labelText: 'Quantity'),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    quantity = int.tryParse(value) ?? 30;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Special Instructions'),
                  maxLines: 2,
                  onChanged: (value) {
                    instructions = value;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final medication = PrescriptionItem(
                  id: 'med_${DateTime.now().millisecondsSinceEpoch}',
                  drugId: drug.id,
                  drugName: drug.name,
                  dosage: selectedDosage,
                  frequency: selectedFrequency,
                  duration: duration,
                  instructions: instructions,
                  quantity: quantity,
                  genericName: drug.genericName,
                  manufacturer: drug.manufacturer,
                  price: drug.price,
                );
                setState(() {
                  _medications.add(medication);
                });
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCategoryDrugs(String category, PrescriptionProvider provider) {
    final drugs = provider.getDrugsByCategory(category);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$category Medications'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: ListView.builder(
            itemCount: drugs.length,
            itemBuilder: (context, index) {
              final drug = drugs[index];
              return ListTile(
                title: Text(drug.name),
                subtitle: Text(drug.genericName),
                onTap: () {
                  Navigator.pop(context);
                  _showAddMedicationDialog(drug);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _editMedication(int index) {
    // TODO: Implement edit medication dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Edit medication functionality coming soon')),
    );
  }

  void _removeMedication(int index) {
    setState(() {
      _medications.removeAt(index);
    });
  }

  void _showAddLabTestDialog() {
    final controller = TextEditingController();
    String category = 'Chemistry';
    bool isUrgent = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Lab Test'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                decoration: const InputDecoration(labelText: 'Test Name'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: ['Chemistry', 'Hematology', 'Microbiology', 'Pathology', 'Radiology']
                    .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                    .toList(),
                onChanged: (value) {
                  setDialogState(() {
                    category = value ?? 'Chemistry';
                  });
                },
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                title: const Text('Urgent'),
                value: isUrgent,
                onChanged: (value) {
                  setDialogState(() {
                    isUrgent = value ?? false;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  final test = LabTest(
                    id: 'test_${DateTime.now().millisecondsSinceEpoch}',
                    testName: controller.text,
                    category: category,
                    isUrgent: isUrgent,
                  );
                  setState(() {
                    _labTests.add(test);
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _saveDraft() {
    // TODO: Save prescription as draft
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Draft saved')),
    );
  }

  Future<void> _issuePrescription() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = context.read<AuthProvider>();
      final prescriptionProvider = context.read<PrescriptionProvider>();
      
      // Create prescription with signature
      final signatureData = await _signatureController.toPngBytes();
      final digitalSignature = signatureData != null 
          ? 'signature_${DateTime.now().millisecondsSinceEpoch}'
          : null;

      final prescription = Prescription(
        id: 'presc_${DateTime.now().millisecondsSinceEpoch}',
        patientId: widget.patientId,
        doctorId: authProvider.doctorId!,
        doctorName: authProvider.doctorName!,
        dateIssued: DateTime.now(),
        medications: _medications,
        status: 'Issued',
        notes: _notesController.text,
        digitalSignature: digitalSignature,
        pharmacyId: null,
        recommendedLabTests: _labTests,
        expiryDate: DateTime.now().add(const Duration(days: 90)),
      );

      await prescriptionProvider.addPrescription(prescription);

      if (mounted) {
        setState(() {
          _prescriptionStatus = 'Issued';
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Prescription issued successfully')),
        );
        
        // Show pharmacy options
        _showPharmacyOptions(prescription.id);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error issuing prescription: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showPharmacyOptions(String prescriptionId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send to Pharmacy'),
        content: const Text('Would you like to send this prescription to a pharmacy?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.go('/home');
            },
            child: const Text('Later'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _selectPharmacy(prescriptionId);
            },
            child: const Text('Send Now'),
          ),
        ],
      ),
    );
  }

  void _selectPharmacy(String prescriptionId) {
    // TODO: Implement pharmacy selection
    final pharmacies = ['CVS Pharmacy', 'Walgreens', 'Rite Aid', 'Local Pharmacy'];
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Pharmacy'),
        content: SizedBox(
          width: double.maxFinite,
          height: 200,
          child: ListView.builder(
            itemCount: pharmacies.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(pharmacies[index]),
                onTap: () async {
                  Navigator.pop(context);
                  await context.read<PrescriptionProvider>()
                      .sendToPharmacy(prescriptionId, 'pharmacy_${index + 1}');
                  
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Sent to ${pharmacies[index]}')),
                    );
                    context.go('/home');
                  }
                },
              );
            },
          ),
        ),
      ),
    );
  }
}