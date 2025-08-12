import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repository.dart';
import '../models/appointment.dart';

final selectedCalendarViewProvider = StateProvider<String>((ref) => 'day');
final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

final appointmentsForViewProvider = Provider<List<Appointment>>((ref) {
  final repo = ref.watch(repositoryProvider);
  final view = ref.watch(selectedCalendarViewProvider);
  final day = ref.watch(selectedDateProvider);

  DateTime from;
  DateTime to;
  switch (view) {
    case 'day':
      from = DateTime(day.year, day.month, day.day, 0, 0, 0);
      to = DateTime(day.year, day.month, day.day, 23, 59, 59);
      break;
    case 'week':
      final weekday = day.weekday; // 1=Mon
      from = DateTime(day.year, day.month, day.day).subtract(Duration(days: weekday - 1));
      to = from.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
      break;
    default:
      from = DateTime(day.year, day.month, 1);
      to = DateTime(day.year, day.month + 1, 0, 23, 59, 59);
  }

  return repo.getAppointmentsInRange(from, to);
});