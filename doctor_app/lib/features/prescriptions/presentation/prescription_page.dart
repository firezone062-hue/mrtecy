import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:signature/signature.dart';
import '../../../data/repository.dart';
import '../../prescriptions/models/drug.dart';
import '../../prescriptions/models/prescription.dart';

class PrescriptionPage extends ConsumerStatefulWidget {
  const PrescriptionPage({super.key, required this.patientId});
  final String patientId;

  @override
  ConsumerState<PrescriptionPage> createState() => _PrescriptionPageState();
}

class _PrescriptionPageState extends ConsumerState<PrescriptionPage> {
  final List<PrescriptionItem> _items = [];
  final SignatureController _signatureController = SignatureController(penStrokeWidth: 2);
  final TextEditingController _noteController = TextEditingController();

  Future<void> _addDrugItem(Drug d) async {
    final dosageController = TextEditingController();
    final frequencyController = TextEditingController(text: '1-0-1');
    final durationController = TextEditingController(text: '5');
    final instructionsController = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Add ${d.name}')
        ,content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: dosageController, decoration: const InputDecoration(labelText: 'Dosage (e.g., 500 mg)')),
            TextField(controller: frequencyController, decoration: const InputDecoration(labelText: 'Frequency (e.g., 1-0-1)')),
            TextField(controller: durationController, decoration: const InputDecoration(labelText: 'Duration (days)'), keyboardType: TextInputType.number),
            TextField(controller: instructionsController, decoration: const InputDecoration(labelText: 'Instructions')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Add')),
        ],
      ),
    );

    if (ok == true) {
      setState(() {
        _items.add(PrescriptionItem(
          drugId: d.id,
          drugName: d.name,
          dosage: dosageController.text,
          frequency: frequencyController.text,
          durationDays: int.tryParse(durationController.text) ?? 0,
          instructions: instructionsController.text.isEmpty ? null : instructionsController.text,
        ));
      });
    }
  }

  Future<void> _savePrescription() async {
    final repo = ref.read(repositoryProvider);
    String? signatureBase64;
    if (_signatureController.isNotEmpty) {
      final raw = await _signatureController.toPngBytes();
      if (raw != null) {
        signatureBase64 = base64Encode(raw);
      }
    }
    final p = repo.createPrescription(
      patientId: widget.patientId,
      items: _items,
      signatureBase64: signatureBase64,
      notes: _noteController.text.isEmpty ? null : _noteController.text,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prescription issued and linked to pharmacy/lab')));
      Navigator.pop(context, p);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(repositoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('New Prescription')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TypeAheadField<Drug>(
            suggestionsCallback: (pattern) async => repo.searchDrugs(pattern),
            builder: (context, controller, focusNode) => TextField(
              controller: controller,
              focusNode: focusNode,
              decoration: const InputDecoration(
                labelText: 'Search drug',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            itemBuilder: (context, d) => ListTile(title: Text(d.name), subtitle: Text([d.strength, d.form].whereType<String>().join(' • '))),
            onSelected: (d) => _addDrugItem(d),
          ),
          const SizedBox(height: 16),
          const Text('Items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (_items.isEmpty)
            const Text('No items yet')
          else
            ..._items.map((e) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.medication_outlined),
                    title: Text(e.drugName),
                    subtitle: Text('${e.dosage} • ${e.frequency} • ${e.durationDays} days'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => setState(() => _items.remove(e)),
                    ),
                  ),
                )),
          const SizedBox(height: 16),
          const Text('Doctor Signature', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            height: 160,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Signature(controller: _signatureController, backgroundColor: Colors.white),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton(onPressed: () => _signatureController.clear(), child: const Text('Clear Signature')),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _noteController,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Notes for pharmacist / instructions'),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _items.isEmpty ? null : _savePrescription,
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Issue Prescription'),
          ),
        ],
      ),
    );
  }
}