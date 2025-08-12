import 'package:flutter/foundation.dart';
import 'package:doctor_app/models/appointment.dart';
import 'package:doctor_app/services/database_service.dart';
import 'dart:convert';

enum AppointmentView { daily, weekly, monthly }

class AppointmentProvider extends ChangeNotifier {
  List<Appointment> _appointments = [];
  AppointmentView _currentView = AppointmentView.daily;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  List<Appointment> get appointments => _appointments;
  AppointmentView get currentView => _currentView;
  DateTime get selectedDate => _selectedDate;
  bool get isLoading => _isLoading;

  List<Appointment> get filteredAppointments {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    
    switch (_currentView) {
      case AppointmentView.daily:
        final selectedDay = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
        final nextDay = selectedDay.add(const Duration(days: 1));
        return _appointments.where((appointment) =>
          appointment.dateTime.isAfter(selectedDay.subtract(const Duration(milliseconds: 1))) &&
          appointment.dateTime.isBefore(nextDay)
        ).toList();
        
      case AppointmentView.weekly:
        final startOfWeek = _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 7));
        return _appointments.where((appointment) =>
          appointment.dateTime.isAfter(startOfWeek.subtract(const Duration(milliseconds: 1))) &&
          appointment.dateTime.isBefore(endOfWeek)
        ).toList();
        
      case AppointmentView.monthly:
        final startOfMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
        final endOfMonth = DateTime(_selectedDate.year, _selectedDate.month + 1, 1);
        return _appointments.where((appointment) =>
          appointment.dateTime.isAfter(startOfMonth.subtract(const Duration(milliseconds: 1))) &&
          appointment.dateTime.isBefore(endOfMonth)
        ).toList();
    }
  }

  List<Appointment> get upcomingAppointments {
    final now = DateTime.now();
    return _appointments.where((appointment) =>
      appointment.dateTime.isAfter(now) &&
      appointment.status.toLowerCase() == 'scheduled'
    ).take(5).toList();
  }

  List<Appointment> get todaysAppointments {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    
    return _appointments.where((appointment) =>
      appointment.dateTime.isAfter(startOfDay.subtract(const Duration(milliseconds: 1))) &&
      appointment.dateTime.isBefore(endOfDay)
    ).toList();
  }

  AppointmentProvider() {
    _loadAppointments();
  }

  void setView(AppointmentView view) {
    _currentView = view;
    notifyListeners();
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  Future<void> _loadAppointments() async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = await DatabaseService.instance.database;
      final maps = await db.query('appointments', orderBy: 'dateTime ASC');
      
      _appointments = maps.map((map) => Appointment.fromJson(map)).toList();
      
      // If no appointments exist, create some sample data
      if (_appointments.isEmpty) {
        await _createSampleAppointments();
      }
    } catch (e) {
      debugPrint('Error loading appointments: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _createSampleAppointments() async {
    final now = DateTime.now();
    final sampleAppointments = [
      Appointment(
        id: 'app_001',
        patientId: 'pat_001',
        patientName: 'John Smith',
        dateTime: now.add(const Duration(hours: 2)),
        consultationType: 'Online',
        status: 'Scheduled',
        duration: 30,
        meetingLink: 'https://meet.google.com/abc-def-ghi',
        notes: 'Follow-up consultation for hypertension',
      ),
      Appointment(
        id: 'app_002',
        patientId: 'pat_002',
        patientName: 'Emma Davis',
        dateTime: now.add(const Duration(hours: 4)),
        consultationType: 'Offline',
        status: 'Scheduled',
        duration: 45,
        notes: 'Routine check-up and blood pressure monitoring',
      ),
      Appointment(
        id: 'app_003',
        patientId: 'pat_003',
        patientName: 'Michael Johnson',
        dateTime: now.add(const Duration(days: 1, hours: 2)),
        consultationType: 'Online',
        status: 'Scheduled',
        duration: 30,
        meetingLink: 'https://meet.google.com/xyz-abc-def',
        notes: 'Diabetes management consultation',
      ),
      Appointment(
        id: 'app_004',
        patientId: 'pat_004',
        patientName: 'Sarah Wilson',
        dateTime: now.add(const Duration(days: 2, hours: 1)),
        consultationType: 'Offline',
        status: 'Scheduled',
        duration: 60,
        notes: 'Initial consultation for new patient',
      ),
      Appointment(
        id: 'app_005',
        patientId: 'pat_005',
        patientName: 'Robert Brown',
        dateTime: now.subtract(const Duration(days: 1)),
        consultationType: 'Online',
        status: 'Completed',
        duration: 30,
        notes: 'Post-surgery follow-up completed successfully',
      ),
    ];

    for (final appointment in sampleAppointments) {
      await addAppointment(appointment);
    }
  }

  Future<void> addAppointment(Appointment appointment) async {
    try {
      final db = await DatabaseService.instance.database;
      await db.insert('appointments', appointment.toJson());
      _appointments.add(appointment);
      _appointments.sort((a, b) => a.dateTime.compareTo(b.dateTime));
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding appointment: $e');
    }
  }

  Future<void> updateAppointment(Appointment appointment) async {
    try {
      final db = await DatabaseService.instance.database;
      await db.update(
        'appointments',
        appointment.toJson(),
        where: 'id = ?',
        whereArgs: [appointment.id],
      );
      
      final index = _appointments.indexWhere((a) => a.id == appointment.id);
      if (index != -1) {
        _appointments[index] = appointment;
        _appointments.sort((a, b) => a.dateTime.compareTo(b.dateTime));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating appointment: $e');
    }
  }

  Future<void> deleteAppointment(String appointmentId) async {
    try {
      final db = await DatabaseService.instance.database;
      await db.delete(
        'appointments',
        where: 'id = ?',
        whereArgs: [appointmentId],
      );
      
      _appointments.removeWhere((a) => a.id == appointmentId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting appointment: $e');
    }
  }

  Future<void> markAppointmentCompleted(String appointmentId, String? notes) async {
    final appointment = _appointments.firstWhere((a) => a.id == appointmentId);
    final updatedAppointment = appointment.copyWith(
      status: 'Completed',
      notes: notes ?? appointment.notes,
    );
    await updateAppointment(updatedAppointment);
  }

  Future<void> rescheduleAppointment(String appointmentId, DateTime newDateTime) async {
    final appointment = _appointments.firstWhere((a) => a.id == appointmentId);
    final updatedAppointment = appointment.copyWith(dateTime: newDateTime);
    await updateAppointment(updatedAppointment);
  }

  int getAppointmentCountForDate(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    
    return _appointments.where((appointment) =>
      appointment.dateTime.isAfter(startOfDay.subtract(const Duration(milliseconds: 1))) &&
      appointment.dateTime.isBefore(endOfDay)
    ).length;
  }

  Future<void> refreshAppointments() async {
    await _loadAppointments();
  }
}