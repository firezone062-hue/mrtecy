import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../features/patients/models/patient.dart';
import '../features/appointments/models/appointment.dart';
import '../features/prescriptions/models/drug.dart';
import '../features/prescriptions/models/prescription.dart';
import '../features/notes/models/note.dart';
import '../features/patients/models/lab_report.dart';

final uuid = const Uuid();

class InMemoryRepository {
  InMemoryRepository() {
    _seed();
  }

  final List<Patient> _patients = [];
  final List<Appointment> _appointments = [];
  final List<Drug> _drugs = [];
  final List<Prescription> _prescriptions = [];
  final List<Note> _notes = [];
  final List<LabReport> _labReports = [];

  void _seed() {
    for (int i = 1; i <= 8; i++) {
      final patient = Patient(
        id: uuid.v4(),
        fullName: 'Patient $i',
        dateOfBirth: DateTime(1980 + i, i, min(28, i + 10)),
        allergies: i % 2 == 0 ? ['Penicillin'] : [],
        conditions: i % 3 == 0 ? ['Hypertension'] : [],
      );
      _patients.add(patient);
      _labReports.add(
        LabReport(
          id: uuid.v4(),
          patientId: patient.id,
          title: 'CBC Report',
          date: DateTime.now().subtract(Duration(days: i * 7)),
          summary: 'All values within normal ranges.',
        ),
      );
    }

    // Simple drug list
    _drugs.addAll([
      Drug(id: uuid.v4(), name: 'Paracetamol', strength: '500 mg', form: 'Tablet'),
      Drug(id: uuid.v4(), name: 'Amoxicillin', strength: '250 mg', form: 'Capsule'),
      Drug(id: uuid.v4(), name: 'Atorvastatin', strength: '10 mg', form: 'Tablet'),
      Drug(id: uuid.v4(), name: 'Metformin', strength: '500 mg', form: 'Tablet'),
      Drug(id: uuid.v4(), name: 'Azithromycin', strength: '500 mg', form: 'Tablet'),
    ]);

    // Appointments for today week and month
    final now = DateTime.now();
    for (final p in _patients) {
      _appointments.add(
        Appointment(
          id: uuid.v4(),
          patientId: p.id,
          start: DateTime(now.year, now.month, now.day, 9 + _patients.indexOf(p)),
          end: DateTime(now.year, now.month, now.day, 10 + _patients.indexOf(p)),
          type: _patients.indexOf(p) % 2 == 0 ? ConsultationType.online : ConsultationType.offline,
        ),
      );
    }
  }

  List<Patient> getPatients() => List.unmodifiable(_patients);
  Patient? getPatient(String id) => _patients.where((p) => p.id == id).firstOrNull;

  List<Appointment> getAppointmentsInRange(DateTime from, DateTime to) {
    return _appointments.where((a) => !a.start.isAfter(to) && !a.end.isBefore(from)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  List<Drug> searchDrugs(String query) {
    final q = query.toLowerCase();
    return _drugs.where((d) => d.name.toLowerCase().contains(q)).take(20).toList();
  }

  Prescription createPrescription({
    required String patientId,
    required List<PrescriptionItem> items,
    String? signatureBase64,
    String? notes,
  }) {
    final p = Prescription(
      id: uuid.v4(),
      patientId: patientId,
      date: DateTime.now(),
      items: items,
      signatureBase64: signatureBase64,
      notes: notes,
    );
    _prescriptions.add(p);
    // Simulate linking to pharmacy and recommending labs
    _recommendLabsForPrescription(p);
    return p;
  }

  List<Prescription> getPrescriptionsForPatient(String patientId) {
    return _prescriptions.where((p) => p.patientId == patientId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  void _recommendLabsForPrescription(Prescription p) {
    // Placeholder: in real life, infer from diagnosis or drugs
    // Here we just log or attach a note
  }

  Note addNote({
    required String patientId,
    required String author,
    required String text,
  }) {
    final note = Note(
      id: uuid.v4(),
      patientId: patientId,
      createdAt: DateTime.now(),
      author: author,
      text: text,
    );
    _notes.add(note);
    return note;
  }

  List<Note> getNotes(String patientId) {
    return _notes.where((n) => n.patientId == patientId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<LabReport> getLabReports(String patientId) {
    return _labReports.where((r) => r.patientId == patientId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }
}

extension FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}

final repositoryProvider = Provider<InMemoryRepository>((ref) => InMemoryRepository());