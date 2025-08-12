import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:doctor_app/providers/auth_provider.dart';
import 'package:doctor_app/providers/appointment_provider.dart';
import 'package:doctor_app/theme/app_theme.dart';
import 'package:doctor_app/widgets/appointment_card.dart';
import 'package:doctor_app/widgets/quick_action_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Dashboard'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  // TODO: Navigate to profile
                  break;
                case 'settings':
                  // TODO: Navigate to settings
                  break;
                case 'logout':
                  _handleLogout(context);
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'profile',
                child: ListTile(
                  leading: Icon(Icons.person),
                  title: Text('Profile'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: ListTile(
                  leading: Icon(Icons.settings),
                  title: Text('Settings'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  leading: Icon(Icons.logout, color: Colors.red),
                  title: Text('Logout', style: TextStyle(color: Colors.red)),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            _buildWelcomeSection(context),
            const SizedBox(height: 24),
            
            // Quick Actions
            _buildQuickActions(context),
            const SizedBox(height: 24),
            
            // Today's Schedule
            _buildTodaysSchedule(context),
            const SizedBox(height: 24),
            
            // Statistics Overview
            _buildStatisticsOverview(context),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(context),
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

  Widget _buildWelcomeSection(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppTheme.primaryBlue,
                  child: Text(
                    authProvider.doctorName?.substring(0, 1) ?? 'D',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back,',
                        style: AppTheme.bodyMedium.copyWith(color: AppTheme.neutralGray),
                      ),
                      Text(
                        authProvider.doctorName ?? 'Doctor',
                        style: AppTheme.headingMedium,
                      ),
                      Text(
                        authProvider.specialty ?? 'Medical Professional',
                        style: AppTheme.bodyMedium.copyWith(color: AppTheme.primaryBlue),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text(
                      DateFormat('EEEE').format(DateTime.now()),
                      style: AppTheme.bodyMedium.copyWith(color: AppTheme.neutralGray),
                    ),
                    Text(
                      DateFormat('MMM dd').format(DateTime.now()),
                      style: AppTheme.headingMedium.copyWith(color: AppTheme.primaryBlue),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Quick Actions', style: AppTheme.headingMedium),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                title: 'Appointments',
                icon: Icons.calendar_today,
                color: AppTheme.primaryBlue,
                onTap: () => context.go('/appointments'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionCard(
                title: 'Patients',
                icon: Icons.people,
                color: AppTheme.medicalGreen,
                onTap: () => context.go('/patients'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                title: 'Prescriptions',
                icon: Icons.description,
                color: AppTheme.warningOrange,
                onTap: () {
                  // TODO: Navigate to prescriptions list
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Prescriptions list coming soon')),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionCard(
                title: 'Reports',
                icon: Icons.analytics,
                color: AppTheme.errorRed,
                onTap: () {
                  // TODO: Navigate to reports
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Reports functionality coming soon')),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTodaysSchedule(BuildContext context) {
    return Consumer<AppointmentProvider>(
      builder: (context, appointmentProvider, child) {
        final todaysAppointments = appointmentProvider.todaysAppointments;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Today's Schedule", style: AppTheme.headingMedium),
                TextButton(
                  onPressed: () => context.go('/appointments'),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (todaysAppointments.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.event_available,
                          size: 48,
                          color: AppTheme.neutralGray.withOpacity(0.5),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No appointments today',
                          style: AppTheme.bodyLarge.copyWith(color: AppTheme.neutralGray),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: todaysAppointments.length > 3 ? 3 : todaysAppointments.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: AppointmentCard(
                      appointment: todaysAppointments[index],
                      onTap: () {
                        // TODO: Navigate to appointment details
                      },
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildStatisticsOverview(BuildContext context) {
    return Consumer<AppointmentProvider>(
      builder: (context, appointmentProvider, child) {
        final totalAppointments = appointmentProvider.appointments.length;
        final completedAppointments = appointmentProvider.appointments
            .where((a) => a.status.toLowerCase() == 'completed')
            .length;
        final upcomingAppointments = appointmentProvider.upcomingAppointments.length;
        final onlineAppointments = appointmentProvider.appointments
            .where((a) => a.consultationType.toLowerCase() == 'online')
            .length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Overview', style: AppTheme.headingMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total Appointments',
                    totalAppointments.toString(),
                    Icons.calendar_month,
                    AppTheme.primaryBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Completed',
                    completedAppointments.toString(),
                    Icons.check_circle,
                    AppTheme.medicalGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Upcoming',
                    upcomingAppointments.toString(),
                    Icons.schedule,
                    AppTheme.warningOrange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Online',
                    onlineAppointments.toString(),
                    Icons.videocam,
                    AppTheme.onlineConsultation,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 24),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.neutralGray),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigation(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_today),
          label: 'Appointments',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.people),
          label: 'Patients',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.description),
          label: 'Prescriptions',
        ),
      ],
      onTap: (index) {
        switch (index) {
          case 0:
            // Already on home
            break;
          case 1:
            context.go('/appointments');
            break;
          case 2:
            context.go('/patients');
            break;
          case 3:
            // TODO: Navigate to prescriptions
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Prescriptions list coming soon')),
            );
            break;
        }
      },
    );
  }

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}