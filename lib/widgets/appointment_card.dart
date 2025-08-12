import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:doctor_app/models/appointment.dart';
import 'package:doctor_app/theme/app_theme.dart';

class AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback? onTap;
  final bool showDate;

  const AppointmentCard({
    super.key,
    required this.appointment,
    this.onTap,
    this.showDate = true,
  });

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm');
    final dateFormat = DateFormat('MMM dd, yyyy');
    final consultationColor = AppTheme.getConsultationTypeColor(appointment.consultationType);

    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row with patient name and consultation type
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      appointment.patientName,
                      style: AppTheme.headingMedium.copyWith(fontSize: 16),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: consultationColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: consultationColor, width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          appointment.isOnline ? Icons.videocam : Icons.location_on,
                          size: 14,
                          color: consultationColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          appointment.consultationType,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: consultationColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 8),
              
              // Time and date information
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 16,
                    color: AppTheme.neutralGray,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    timeFormat.format(appointment.dateTime),
                    style: AppTheme.bodyMedium.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (showDate) ...[
                    const SizedBox(width: 16),
                    Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: AppTheme.neutralGray,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      dateFormat.format(appointment.dateTime),
                      style: AppTheme.bodyMedium,
                    ),
                  ],
                  const Spacer(),
                  Text(
                    '${appointment.duration} min',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.neutralGray,
                    ),
                  ),
                ],
              ),
              
              // Status and notes
              if (appointment.notes != null || appointment.status != 'Scheduled') ...[
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status indicator
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: _getStatusColor(appointment.status).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        appointment.status,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: _getStatusColor(appointment.status),
                        ),
                      ),
                    ),
                    if (appointment.notes != null) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          appointment.notes!,
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.neutralGray,
                            fontSize: 12,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
              
              // Online meeting link for online consultations
              if (appointment.isOnline && appointment.meetingLink != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.link,
                      size: 14,
                      color: AppTheme.primaryBlue,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Meeting link available',
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.primaryBlue,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return AppTheme.medicalGreen;
      case 'scheduled':
        return AppTheme.primaryBlue;
      case 'cancelled':
        return AppTheme.errorRed;
      case 'rescheduled':
        return AppTheme.warningOrange;
      default:
        return AppTheme.neutralGray;
    }
  }
}