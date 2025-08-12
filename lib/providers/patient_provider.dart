import 'package:flutter/foundation.dart';
import 'package:doctor_app/models/patient.dart';
import 'package:doctor_app/services/database_service.dart';
import 'dart:convert';

class PatientProvider extends ChangeNotifier {
  List<Patient> _patients = [];
  bool _isLoading = false;
  String _searchQuery = '';

  List<Patient> get patients => _patients;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  List<Patient> get filteredPatients {
    if (_searchQuery.isEmpty) return _patients;
    
    return _patients.where((patient) {
      final query = _searchQuery.toLowerCase();
      return patient.fullName.toLowerCase().contains(query) ||
             patient.email.toLowerCase().contains(query) ||
             patient.phoneNumber.contains(query);
    }).toList();
  }

  PatientProvider() {
    _loadPatients();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> _loadPatients() async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = await DatabaseService.instance.database;
      final maps = await db.query('patients', orderBy: 'firstName ASC');
      
      _patients = maps.map((map) {
        // Parse JSON fields
        final patientMap = Map<String, dynamic>.from(map);
        patientMap['allergies'] = jsonDecode(map['allergies'] as String);
        patientMap['medicalHistory'] = jsonDecode(map['medicalHistory'] as String);
        patientMap['currentMedications'] = jsonDecode(map['currentMedications'] as String);
        
        return Patient.fromJson(patientMap);
      }).toList();
      
      // If no patients exist, create some sample data
      if (_patients.isEmpty) {
        await _createSamplePatients();
      }
    } catch (e) {
      debugPrint('Error loading patients: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _createSamplePatients() async {
    final now = DateTime.now();
    final samplePatients = [
      Patient(
        id: 'pat_001',
        firstName: 'John',
        lastName: 'Smith',
        dateOfBirth: DateTime(1980, 5, 15),
        gender: 'Male',
        phoneNumber: '+1234567890',
        email: 'john.smith@email.com',
        address: '123 Main St, City, State 12345',
        emergencyContact: 'Jane Smith - +1234567891',
        bloodType: 'O+',
        allergies: ['Penicillin', 'Shellfish'],
        medicalHistory: [
          MedicalHistory(
            id: 'mh_001',
            condition: 'Hypertension',
            description: 'High blood pressure diagnosed during routine check-up',
            diagnosisDate: DateTime(2020, 3, 10),
            severity: 'Moderate',
            status: 'Active',
            treatment: 'Lisinopril 10mg daily',
          ),
        ],
        currentMedications: ['Lisinopril 10mg', 'Aspirin 81mg'],
        createdAt: now.subtract(const Duration(days: 365)),
        updatedAt: now,
      ),
      Patient(
        id: 'pat_002',
        firstName: 'Emma',
        lastName: 'Davis',
        dateOfBirth: DateTime(1992, 8, 22),
        gender: 'Female',
        phoneNumber: '+1234567892',
        email: 'emma.davis@email.com',
        address: '456 Oak Ave, City, State 12345',
        emergencyContact: 'Michael Davis - +1234567893',
        bloodType: 'A+',
        allergies: ['Latex'],
        medicalHistory: [
          MedicalHistory(
            id: 'mh_002',
            condition: 'Asthma',
            description: 'Mild asthma, exercise-induced',
            diagnosisDate: DateTime(2015, 6, 5),
            severity: 'Mild',
            status: 'Active',
            treatment: 'Albuterol inhaler as needed',
          ),
        ],
        currentMedications: ['Albuterol inhaler'],
        createdAt: now.subtract(const Duration(days: 200)),
        updatedAt: now,
      ),
      Patient(
        id: 'pat_003',
        firstName: 'Michael',
        lastName: 'Johnson',
        dateOfBirth: DateTime(1975, 12, 3),
        gender: 'Male',
        phoneNumber: '+1234567894',
        email: 'michael.johnson@email.com',
        address: '789 Pine St, City, State 12345',
        emergencyContact: 'Sarah Johnson - +1234567895',
        bloodType: 'B-',
        allergies: ['Pollen', 'Dust mites'],
        medicalHistory: [
          MedicalHistory(
            id: 'mh_003',
            condition: 'Type 2 Diabetes',
            description: 'Diabetes mellitus type 2, well controlled',
            diagnosisDate: DateTime(2018, 11, 20),
            severity: 'Moderate',
            status: 'Active',
            treatment: 'Metformin 1000mg twice daily, diet and exercise',
          ),
        ],
        currentMedications: ['Metformin 1000mg', 'Multivitamin'],
        createdAt: now.subtract(const Duration(days: 150)),
        updatedAt: now,
      ),
      Patient(
        id: 'pat_004',
        firstName: 'Sarah',
        lastName: 'Wilson',
        dateOfBirth: DateTime(1988, 4, 18),
        gender: 'Female',
        phoneNumber: '+1234567896',
        email: 'sarah.wilson@email.com',
        address: '321 Elm St, City, State 12345',
        emergencyContact: 'Robert Wilson - +1234567897',
        bloodType: 'AB+',
        allergies: [],
        medicalHistory: [],
        currentMedications: [],
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now,
      ),
      Patient(
        id: 'pat_005',
        firstName: 'Robert',
        lastName: 'Brown',
        dateOfBirth: DateTime(1965, 9, 7),
        gender: 'Male',
        phoneNumber: '+1234567898',
        email: 'robert.brown@email.com',
        address: '654 Maple Ave, City, State 12345',
        emergencyContact: 'Linda Brown - +1234567899',
        bloodType: 'O-',
        allergies: ['Iodine'],
        medicalHistory: [
          MedicalHistory(
            id: 'mh_004',
            condition: 'Coronary Artery Disease',
            description: 'Post-MI, stent placement 2019',
            diagnosisDate: DateTime(2019, 8, 15),
            severity: 'Severe',
            status: 'Active',
            treatment: 'Dual antiplatelet therapy, statin, beta-blocker',
          ),
        ],
        currentMedications: ['Clopidogrel 75mg', 'Atorvastatin 40mg', 'Metoprolol 50mg'],
        createdAt: now.subtract(const Duration(days: 90)),
        updatedAt: now,
      ),
    ];

    for (final patient in samplePatients) {
      await addPatient(patient);
    }
  }

  Future<void> addPatient(Patient patient) async {
    try {
      final db = await DatabaseService.instance.database;
      final patientMap = patient.toJson();
      
      // Convert lists to JSON strings for storage
      patientMap['allergies'] = jsonEncode(patient.allergies);
      patientMap['medicalHistory'] = jsonEncode(patient.medicalHistory.map((e) => e.toJson()).toList());
      patientMap['currentMedications'] = jsonEncode(patient.currentMedications);
      
      await db.insert('patients', patientMap);
      _patients.add(patient);
      _patients.sort((a, b) => a.firstName.compareTo(b.firstName));
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding patient: $e');
    }
  }

  Future<void> updatePatient(Patient patient) async {
    try {
      final db = await DatabaseService.instance.database;
      final patientMap = patient.toJson();
      
      // Convert lists to JSON strings for storage
      patientMap['allergies'] = jsonEncode(patient.allergies);
      patientMap['medicalHistory'] = jsonEncode(patient.medicalHistory.map((e) => e.toJson()).toList());
      patientMap['currentMedications'] = jsonEncode(patient.currentMedications);
      
      await db.update(
        'patients',
        patientMap,
        where: 'id = ?',
        whereArgs: [patient.id],
      );
      
      final index = _patients.indexWhere((p) => p.id == patient.id);
      if (index != -1) {
        _patients[index] = patient;
        _patients.sort((a, b) => a.firstName.compareTo(b.firstName));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating patient: $e');
    }
  }

  Future<void> deletePatient(String patientId) async {
    try {
      final db = await DatabaseService.instance.database;
      await db.delete(
        'patients',
        where: 'id = ?',
        whereArgs: [patientId],
      );
      
      _patients.removeWhere((p) => p.id == patientId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting patient: $e');
    }
  }

  Patient? getPatientById(String patientId) {
    try {
      return _patients.firstWhere((p) => p.id == patientId);
    } catch (e) {
      return null;
    }
  }

  Future<void> addMedicalHistory(String patientId, MedicalHistory history) async {
    final patient = getPatientById(patientId);
    if (patient != null) {
      final updatedHistory = List<MedicalHistory>.from(patient.medicalHistory);
      updatedHistory.add(history);
      
      final updatedPatient = patient.copyWith(
        medicalHistory: updatedHistory,
        updatedAt: DateTime.now(),
      );
      
      await updatePatient(updatedPatient);
    }
  }

  Future<void> updateMedicalHistory(String patientId, MedicalHistory history) async {
    final patient = getPatientById(patientId);
    if (patient != null) {
      final updatedHistory = patient.medicalHistory.map((h) {
        return h.id == history.id ? history : h;
      }).toList();
      
      final updatedPatient = patient.copyWith(
        medicalHistory: updatedHistory,
        updatedAt: DateTime.now(),
      );
      
      await updatePatient(updatedPatient);
    }
  }

  Future<void> addAllergy(String patientId, String allergy) async {
    final patient = getPatientById(patientId);
    if (patient != null) {
      final updatedAllergies = List<String>.from(patient.allergies);
      if (!updatedAllergies.contains(allergy)) {
        updatedAllergies.add(allergy);
        
        final updatedPatient = patient.copyWith(
          allergies: updatedAllergies,
          updatedAt: DateTime.now(),
        );
        
        await updatePatient(updatedPatient);
      }
    }
  }

  Future<void> removeAllergy(String patientId, String allergy) async {
    final patient = getPatientById(patientId);
    if (patient != null) {
      final updatedAllergies = List<String>.from(patient.allergies);
      updatedAllergies.remove(allergy);
      
      final updatedPatient = patient.copyWith(
        allergies: updatedAllergies,
        updatedAt: DateTime.now(),
      );
      
      await updatePatient(updatedPatient);
    }
  }

  Future<void> addMedication(String patientId, String medication) async {
    final patient = getPatientById(patientId);
    if (patient != null) {
      final updatedMedications = List<String>.from(patient.currentMedications);
      if (!updatedMedications.contains(medication)) {
        updatedMedications.add(medication);
        
        final updatedPatient = patient.copyWith(
          currentMedications: updatedMedications,
          updatedAt: DateTime.now(),
        );
        
        await updatePatient(updatedPatient);
      }
    }
  }

  Future<void> removeMedication(String patientId, String medication) async {
    final patient = getPatientById(patientId);
    if (patient != null) {
      final updatedMedications = List<String>.from(patient.currentMedications);
      updatedMedications.remove(medication);
      
      final updatedPatient = patient.copyWith(
        currentMedications: updatedMedications,
        updatedAt: DateTime.now(),
      );
      
      await updatePatient(updatedPatient);
    }
  }

  Future<void> refreshPatients() async {
    await _loadPatients();
  }

  List<Patient> getRecentPatients({int limit = 5}) {
    final sortedPatients = List<Patient>.from(_patients);
    sortedPatients.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return sortedPatients.take(limit).toList();
  }

  List<Patient> getPatientsWithActiveConditions() {
    return _patients.where((patient) {
      return patient.medicalHistory.any((history) => 
        history.status.toLowerCase() == 'active');
    }).toList();
  }
}