import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'features/appointments/presentation/appointments_page.dart';
import 'features/patients/presentation/patient_profile_page.dart';
import 'features/prescriptions/presentation/prescription_page.dart';
import 'features/notes/presentation/notes_page.dart';
import 'features/dashboard/dashboard_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    routes: [
      GoRoute(
        path: '/',
        name: 'dashboard',
        builder: (context, state) => const DashboardPage(),
        routes: [
          GoRoute(
            path: 'appointments',
            name: 'appointments',
            builder: (context, state) => const AppointmentsPage(),
          ),
          GoRoute(
            path: 'patient/:id',
            name: 'patientProfile',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return PatientProfilePage(patientId: id);
            },
          ),
          GoRoute(
            path: 'prescription/:patientId',
            name: 'prescription',
            builder: (context, state) {
              final id = state.pathParameters['patientId']!;
              return PrescriptionPage(patientId: id);
            },
          ),
          GoRoute(
            path: 'notes/:patientId',
            name: 'notes',
            builder: (context, state) {
              final id = state.pathParameters['patientId']!;
              return NotesPage(patientId: id);
            },
          ),
        ],
      ),
    ],
  );
});