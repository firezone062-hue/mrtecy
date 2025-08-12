import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repository.dart';
import '../models/patient.dart';
import '../models/lab_report.dart';
import '../../notes/models/note.dart';
import '../../prescriptions/models/prescription.dart';

final allPatientsProvider = Provider<List<Patient>>((ref) {
  return ref.watch(repositoryProvider).getPatients();
});

final patientByIdProvider = Provider.family<Patient?, String>((ref, id) {
  return ref.watch(repositoryProvider).getPatient(id);
});

final labReportsForPatientProvider = Provider.family<List<LabReport>, String>((ref, id) {
  return ref.watch(repositoryProvider).getLabReports(id);
});

final notesForPatientProvider = Provider.family<List<Note>, String>((ref, id) {
  return ref.watch(repositoryProvider).getNotes(id);
});

final prescriptionsForPatientProvider = Provider.family<List<Prescription>, String>((ref, id) {
  return ref.watch(repositoryProvider).getPrescriptionsForPatient(id);
});