import 'package:flutter/foundation.dart';
import 'package:doctor_app/models/prescription.dart';
import 'package:doctor_app/services/database_service.dart';
import 'dart:convert';

class PrescriptionProvider extends ChangeNotifier {
  List<Prescription> _prescriptions = [];
  List<Drug> _drugs = [];
  bool _isLoading = false;
  String _searchQuery = '';

  List<Prescription> get prescriptions => _prescriptions;
  List<Drug> get drugs => _drugs;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  List<Drug> get filteredDrugs {
    if (_searchQuery.isEmpty) return _drugs;
    
    return _drugs.where((drug) {
      final query = _searchQuery.toLowerCase();
      return drug.name.toLowerCase().contains(query) ||
             drug.genericName.toLowerCase().contains(query) ||
             drug.category.toLowerCase().contains(query);
    }).toList();
  }

  PrescriptionProvider() {
    _loadPrescriptions();
    _loadDrugs();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> _loadPrescriptions() async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = await DatabaseService.instance.database;
      final maps = await db.query('prescriptions', orderBy: 'dateIssued DESC');
      
      _prescriptions = maps.map((map) {
        final prescriptionMap = Map<String, dynamic>.from(map);
        prescriptionMap['medications'] = jsonDecode(map['medications'] as String);
        prescriptionMap['recommendedLabTests'] = jsonDecode(map['recommendedLabTests'] as String);
        
        return Prescription.fromJson(prescriptionMap);
      }).toList();
      
    } catch (e) {
      debugPrint('Error loading prescriptions: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadDrugs() async {
    try {
      final db = await DatabaseService.instance.database;
      final maps = await db.query('drugs', orderBy: 'name ASC');
      
      _drugs = maps.map((map) {
        final drugMap = Map<String, dynamic>.from(map);
        drugMap['dosages'] = jsonDecode(map['dosages'] as String);
        drugMap['frequencies'] = jsonDecode(map['frequencies'] as String);
        
        return Drug.fromJson(drugMap);
      }).toList();
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading drugs: $e');
    }
  }

  Future<void> addPrescription(Prescription prescription) async {
    try {
      final db = await DatabaseService.instance.database;
      final prescriptionMap = prescription.toJson();
      
      // Convert lists to JSON strings for storage
      prescriptionMap['medications'] = jsonEncode(
        prescription.medications.map((e) => e.toJson()).toList()
      );
      prescriptionMap['recommendedLabTests'] = jsonEncode(
        prescription.recommendedLabTests.map((e) => e.toJson()).toList()
      );
      
      await db.insert('prescriptions', prescriptionMap);
      _prescriptions.insert(0, prescription);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding prescription: $e');
    }
  }

  Future<void> updatePrescription(Prescription prescription) async {
    try {
      final db = await DatabaseService.instance.database;
      final prescriptionMap = prescription.toJson();
      
      // Convert lists to JSON strings for storage
      prescriptionMap['medications'] = jsonEncode(
        prescription.medications.map((e) => e.toJson()).toList()
      );
      prescriptionMap['recommendedLabTests'] = jsonEncode(
        prescription.recommendedLabTests.map((e) => e.toJson()).toList()
      );
      
      await db.update(
        'prescriptions',
        prescriptionMap,
        where: 'id = ?',
        whereArgs: [prescription.id],
      );
      
      final index = _prescriptions.indexWhere((p) => p.id == prescription.id);
      if (index != -1) {
        _prescriptions[index] = prescription;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating prescription: $e');
    }
  }

  Future<void> deletePrescription(String prescriptionId) async {
    try {
      final db = await DatabaseService.instance.database;
      await db.delete(
        'prescriptions',
        where: 'id = ?',
        whereArgs: [prescriptionId],
      );
      
      _prescriptions.removeWhere((p) => p.id == prescriptionId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting prescription: $e');
    }
  }

  Future<void> signPrescription(String prescriptionId, String digitalSignature) async {
    final prescription = _prescriptions.firstWhere((p) => p.id == prescriptionId);
    final signedPrescription = Prescription(
      id: prescription.id,
      patientId: prescription.patientId,
      doctorId: prescription.doctorId,
      doctorName: prescription.doctorName,
      dateIssued: prescription.dateIssued,
      medications: prescription.medications,
      status: 'Issued',
      notes: prescription.notes,
      digitalSignature: digitalSignature,
      pharmacyId: prescription.pharmacyId,
      recommendedLabTests: prescription.recommendedLabTests,
      expiryDate: prescription.expiryDate,
    );
    
    await updatePrescription(signedPrescription);
  }

  Future<void> sendToPharmacy(String prescriptionId, String pharmacyId) async {
    final prescription = _prescriptions.firstWhere((p) => p.id == prescriptionId);
    final updatedPrescription = Prescription(
      id: prescription.id,
      patientId: prescription.patientId,
      doctorId: prescription.doctorId,
      doctorName: prescription.doctorName,
      dateIssued: prescription.dateIssued,
      medications: prescription.medications,
      status: 'Sent to Pharmacy',
      notes: prescription.notes,
      digitalSignature: prescription.digitalSignature,
      pharmacyId: pharmacyId,
      recommendedLabTests: prescription.recommendedLabTests,
      expiryDate: prescription.expiryDate,
    );
    
    await updatePrescription(updatedPrescription);
  }

  Drug? getDrugById(String drugId) {
    try {
      return _drugs.firstWhere((d) => d.id == drugId);
    } catch (e) {
      return null;
    }
  }

  List<Drug> getDrugsByCategory(String category) {
    return _drugs.where((drug) => 
      drug.category.toLowerCase() == category.toLowerCase()
    ).toList();
  }

  List<String> getDrugCategories() {
    final categories = _drugs.map((drug) => drug.category).toSet().toList();
    categories.sort();
    return categories;
  }

  List<Drug> searchDrugs(String query) {
    if (query.isEmpty) return _drugs;
    
    final lowerQuery = query.toLowerCase();
    return _drugs.where((drug) {
      return drug.name.toLowerCase().contains(lowerQuery) ||
             drug.genericName.toLowerCase().contains(lowerQuery) ||
             drug.category.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  List<Prescription> getPrescriptionsByPatient(String patientId) {
    return _prescriptions.where((p) => p.patientId == patientId).toList();
  }

  List<Prescription> getPrescriptionsByStatus(String status) {
    return _prescriptions.where((p) => 
      p.status.toLowerCase() == status.toLowerCase()
    ).toList();
  }

  Future<void> addDrug(Drug drug) async {
    try {
      final db = await DatabaseService.instance.database;
      final drugMap = drug.toJson();
      
      // Convert lists to JSON strings for storage
      drugMap['dosages'] = jsonEncode(drug.dosages);
      drugMap['frequencies'] = jsonEncode(drug.frequencies);
      
      await db.insert('drugs', drugMap);
      _drugs.add(drug);
      _drugs.sort((a, b) => a.name.compareTo(b.name));
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding drug: $e');
    }
  }

  Future<void> updateDrug(Drug drug) async {
    try {
      final db = await DatabaseService.instance.database;
      final drugMap = drug.toJson();
      
      // Convert lists to JSON strings for storage
      drugMap['dosages'] = jsonEncode(drug.dosages);
      drugMap['frequencies'] = jsonEncode(drug.frequencies);
      
      await db.update(
        'drugs',
        drugMap,
        where: 'id = ?',
        whereArgs: [drug.id],
      );
      
      final index = _drugs.indexWhere((d) => d.id == drug.id);
      if (index != -1) {
        _drugs[index] = drug;
        _drugs.sort((a, b) => a.name.compareTo(b.name));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating drug: $e');
    }
  }

  Future<void> refreshPrescriptions() async {
    await _loadPrescriptions();
  }

  Future<void> refreshDrugs() async {
    await _loadDrugs();
  }

  // Drug interaction checking (simplified)
  List<String> checkDrugInteractions(List<PrescriptionItem> medications) {
    final interactions = <String>[];
    
    // Simple interaction checking logic
    // In a real app, this would connect to a comprehensive drug interaction database
    
    for (int i = 0; i < medications.length; i++) {
      for (int j = i + 1; j < medications.length; j++) {
        final drug1 = medications[i].drugName.toLowerCase();
        final drug2 = medications[j].drugName.toLowerCase();
        
        // Example interactions
        if ((drug1.contains('warfarin') && drug2.contains('aspirin')) ||
            (drug1.contains('aspirin') && drug2.contains('warfarin'))) {
          interactions.add('Warning: Warfarin and Aspirin may increase bleeding risk');
        }
        
        if ((drug1.contains('lisinopril') && drug2.contains('potassium')) ||
            (drug1.contains('potassium') && drug2.contains('lisinopril'))) {
          interactions.add('Caution: ACE inhibitors with potassium may cause hyperkalemia');
        }
      }
    }
    
    return interactions;
  }

  // Dosage calculation helper
  String calculateDosage(Drug drug, double patientWeight, String condition) {
    // Simplified dosage calculation
    // In a real app, this would use complex medical algorithms
    
    if (drug.dosages.isNotEmpty) {
      return drug.dosages.first;
    }
    
    return 'Standard dosage - consult guidelines';
  }

  // Get recommended lab tests based on medications
  List<LabTest> getRecommendedLabTests(List<PrescriptionItem> medications) {
    final tests = <LabTest>[];
    
    for (final medication in medications) {
      final drugName = medication.drugName.toLowerCase();
      
      if (drugName.contains('warfarin')) {
        tests.add(LabTest(
          id: 'test_${DateTime.now().millisecondsSinceEpoch}',
          testName: 'PT/INR',
          category: 'Coagulation',
          reason: 'Monitor warfarin therapy',
          isUrgent: false,
          instructions: 'Check before starting therapy and regularly during treatment',
        ));
      }
      
      if (drugName.contains('metformin')) {
        tests.add(LabTest(
          id: 'test_${DateTime.now().millisecondsSinceEpoch + 1}',
          testName: 'Kidney Function Panel',
          category: 'Chemistry',
          reason: 'Monitor for metformin-associated lactic acidosis',
          isUrgent: false,
          instructions: 'Check before starting and every 6 months',
        ));
      }
      
      if (drugName.contains('lisinopril') || drugName.contains('enalapril')) {
        tests.add(LabTest(
          id: 'test_${DateTime.now().millisecondsSinceEpoch + 2}',
          testName: 'Comprehensive Metabolic Panel',
          category: 'Chemistry',
          reason: 'Monitor kidney function and electrolytes',
          isUrgent: false,
          instructions: 'Check 1-2 weeks after starting or dose changes',
        ));
      }
    }
    
    return tests;
  }
}