import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:doctor_app/providers/appointment_provider.dart';
import 'package:doctor_app/theme/app_theme.dart';
import 'package:doctor_app/widgets/appointment_card.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Appointments'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<AppointmentProvider>().refreshAppointments();
            },
          ),
        ],
      ),
      body: Consumer<AppointmentProvider>(
        builder: (context, appointmentProvider, child) {
          return Column(
            children: [
              // View Toggle
              _buildViewToggle(appointmentProvider),
              
              // Calendar for Monthly View
              if (appointmentProvider.currentView == AppointmentView.monthly)
                _buildCalendar(appointmentProvider),
              
              // Date/Period Selector for Daily/Weekly
              if (appointmentProvider.currentView != AppointmentView.monthly)
                _buildDateSelector(appointmentProvider),
              
              // Appointments List
              Expanded(
                child: _buildAppointmentsList(appointmentProvider),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Add new appointment
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Add appointment functionality coming soon')),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildViewToggle(AppointmentProvider provider) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: SegmentedButton<AppointmentView>(
              segments: const [
                ButtonSegment(
                  value: AppointmentView.daily,
                  label: Text('Daily'),
                  icon: Icon(Icons.today),
                ),
                ButtonSegment(
                  value: AppointmentView.weekly,
                  label: Text('Weekly'),
                  icon: Icon(Icons.view_week),
                ),
                ButtonSegment(
                  value: AppointmentView.monthly,
                  label: Text('Monthly'),
                  icon: Icon(Icons.calendar_month),
                ),
              ],
              selected: {provider.currentView},
              onSelectionChanged: (Set<AppointmentView> selection) {
                provider.setView(selection.first);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar(AppointmentProvider provider) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: TableCalendar(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: provider.selectedDate,
        selectedDayPredicate: (day) => isSameDay(provider.selectedDate, day),
        calendarFormat: CalendarFormat.month,
        startingDayOfWeek: StartingDayOfWeek.monday,
        headerStyle: const HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
        ),
        calendarStyle: CalendarStyle(
          outsideDaysVisible: false,
          weekendTextStyle: AppTheme.bodyMedium,
          holidayTextStyle: AppTheme.bodyMedium,
          markerDecoration: const BoxDecoration(
            color: AppTheme.primaryBlue,
            shape: BoxShape.circle,
          ),
        ),
        onDaySelected: (selectedDay, focusedDay) {
          provider.setSelectedDate(selectedDay);
        },
        eventLoader: (day) {
          final count = provider.getAppointmentCountForDate(day);
          return List.generate(count, (index) => 'appointment');
        },
      ),
    );
  }

  Widget _buildDateSelector(AppointmentProvider provider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              DateTime newDate;
              switch (provider.currentView) {
                case AppointmentView.daily:
                  newDate = provider.selectedDate.subtract(const Duration(days: 1));
                  break;
                case AppointmentView.weekly:
                  newDate = provider.selectedDate.subtract(const Duration(days: 7));
                  break;
                case AppointmentView.monthly:
                  newDate = DateTime(
                    provider.selectedDate.year,
                    provider.selectedDate.month - 1,
                    provider.selectedDate.day,
                  );
                  break;
              }
              provider.setSelectedDate(newDate);
            },
          ),
          Expanded(
            child: GestureDetector(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: provider.selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (date != null) {
                  provider.setSelectedDate(date);
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.neutralGray.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _getDateRangeText(provider),
                  style: AppTheme.headingMedium.copyWith(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              DateTime newDate;
              switch (provider.currentView) {
                case AppointmentView.daily:
                  newDate = provider.selectedDate.add(const Duration(days: 1));
                  break;
                case AppointmentView.weekly:
                  newDate = provider.selectedDate.add(const Duration(days: 7));
                  break;
                case AppointmentView.monthly:
                  newDate = DateTime(
                    provider.selectedDate.year,
                    provider.selectedDate.month + 1,
                    provider.selectedDate.day,
                  );
                  break;
              }
              provider.setSelectedDate(newDate);
            },
          ),
        ],
      ),
    );
  }

  String _getDateRangeText(AppointmentProvider provider) {
    switch (provider.currentView) {
      case AppointmentView.daily:
        return '${provider.selectedDate.day}/${provider.selectedDate.month}/${provider.selectedDate.year}';
      case AppointmentView.weekly:
        final startOfWeek = provider.selectedDate.subtract(
          Duration(days: provider.selectedDate.weekday - 1),
        );
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        return '${startOfWeek.day}/${startOfWeek.month} - ${endOfWeek.day}/${endOfWeek.month}';
      case AppointmentView.monthly:
        return '${_getMonthName(provider.selectedDate.month)} ${provider.selectedDate.year}';
    }
  }

  String _getMonthName(int month) {
    const months = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month];
  }

  Widget _buildAppointmentsList(AppointmentProvider provider) {
    final appointments = provider.filteredAppointments;

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_busy,
              size: 64,
              color: AppTheme.neutralGray.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No appointments found',
              style: AppTheme.headingMedium.copyWith(
                color: AppTheme.neutralGray,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No appointments scheduled for the selected period',
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.neutralGray,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await provider.refreshAppointments();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: appointments.length,
        itemBuilder: (context, index) {
          final appointment = appointments[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppointmentCard(
              appointment: appointment,
              showDate: provider.currentView != AppointmentView.daily,
              onTap: () {
                _showAppointmentDetails(context, appointment, provider);
              },
            ),
          );
        },
      ),
    );
  }

  void _showAppointmentDetails(
    BuildContext context,
    appointment,
    AppointmentProvider provider,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.neutralGray.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                // Appointment details
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appointment.patientName,
                          style: AppTheme.headingLarge,
                        ),
                        const SizedBox(height: 16),
                        
                        // Time and type info
                        _buildDetailRow(
                          'Date & Time',
                          '${appointment.dateTime.day}/${appointment.dateTime.month}/${appointment.dateTime.year} at ${appointment.dateTime.hour}:${appointment.dateTime.minute.toString().padLeft(2, '0')}',
                        ),
                        _buildDetailRow(
                          'Duration',
                          '${appointment.duration} minutes',
                        ),
                        _buildDetailRow(
                          'Consultation Type',
                          appointment.consultationType,
                        ),
                        _buildDetailRow(
                          'Status',
                          appointment.status,
                        ),
                        
                        if (appointment.notes != null) ...[
                          const SizedBox(height: 16),
                          const Text('Notes:', style: AppTheme.headingMedium),
                          const SizedBox(height: 8),
                          Text(
                            appointment.notes!,
                            style: AppTheme.bodyLarge,
                          ),
                        ],
                        
                        if (appointment.isOnline && appointment.meetingLink != null) ...[
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () {
                              // TODO: Open meeting link
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Opening meeting link...')),
                              );
                            },
                            icon: const Icon(Icons.videocam),
                            label: const Text('Join Meeting'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                
                // Action buttons
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          // TODO: Edit appointment
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Edit appointment functionality coming soon')),
                          );
                        },
                        child: const Text('Edit'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: appointment.status.toLowerCase() == 'completed'
                            ? null
                            : () {
                                Navigator.pop(context);
                                _markAsCompleted(context, appointment, provider);
                              },
                        child: const Text('Mark Complete'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: AppTheme.bodyMedium.copyWith(
                fontWeight: FontWeight.w500,
                color: AppTheme.neutralGray,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }

  void _markAsCompleted(
    BuildContext context,
    appointment,
    AppointmentProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as Completed'),
        content: const Text('Are you sure you want to mark this appointment as completed?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await provider.markAppointmentCompleted(appointment.id, null);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Appointment marked as completed')),
                );
              }
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}