import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:doctor_app/providers/appointment_provider.dart';
import 'package:doctor_app/providers/patient_provider.dart';
import 'package:doctor_app/providers/prescription_provider.dart';
import 'package:doctor_app/providers/auth_provider.dart';
import 'package:doctor_app/screens/home_screen.dart';
import 'package:doctor_app/screens/appointments_screen.dart';
import 'package:doctor_app/screens/patients_screen.dart';
import 'package:doctor_app/screens/patient_detail_screen.dart';
import 'package:doctor_app/screens/prescription_screen.dart';
import 'package:doctor_app/screens/login_screen.dart';
import 'package:doctor_app/theme/app_theme.dart';
import 'package:doctor_app/services/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database
  await DatabaseService.instance.database;
  
  runApp(const DoctorApp());
}

class DoctorApp extends StatelessWidget {
  const DoctorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AppointmentProvider()),
        ChangeNotifierProvider(create: (_) => PatientProvider()),
        ChangeNotifierProvider(create: (_) => PrescriptionProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          return MaterialApp.router(
            title: 'Doctor App',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.system,
            routerConfig: _createRouter(authProvider),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }

  GoRouter _createRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: authProvider.isAuthenticated ? '/home' : '/login',
      redirect: (context, state) {
        final isAuthenticated = authProvider.isAuthenticated;
        final isLoginRoute = state.location == '/login';

        if (!isAuthenticated && !isLoginRoute) {
          return '/login';
        }
        if (isAuthenticated && isLoginRoute) {
          return '/home';
        }
        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/appointments',
          builder: (context, state) => const AppointmentsScreen(),
        ),
        GoRoute(
          path: '/patients',
          builder: (context, state) => const PatientsScreen(),
        ),
        GoRoute(
          path: '/patient/:id',
          builder: (context, state) {
            final patientId = state.pathParameters['id']!;
            return PatientDetailScreen(patientId: patientId);
          },
        ),
        GoRoute(
          path: '/prescription/:patientId',
          builder: (context, state) {
            final patientId = state.pathParameters['patientId']!;
            return PrescriptionScreen(patientId: patientId);
          },
        ),
      ],
    );
  }
}