class Appointment {
  final String id;
  final String patientId;
  final String patientName;
  final DateTime dateTime;
  final String consultationType; // 'Online' or 'Offline'
  final String status; // 'Scheduled', 'Completed', 'Cancelled'
  final String? notes;
  final int duration; // in minutes
  final String? meetingLink; // for online consultations

  Appointment({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.dateTime,
    required this.consultationType,
    required this.status,
    this.notes,
    this.duration = 30,
    this.meetingLink,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      patientId: json['patientId'],
      patientName: json['patientName'],
      dateTime: DateTime.parse(json['dateTime']),
      consultationType: json['consultationType'],
      status: json['status'],
      notes: json['notes'],
      duration: json['duration'] ?? 30,
      meetingLink: json['meetingLink'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'patientName': patientName,
      'dateTime': dateTime.toIso8601String(),
      'consultationType': consultationType,
      'status': status,
      'notes': notes,
      'duration': duration,
      'meetingLink': meetingLink,
    };
  }

  Appointment copyWith({
    String? id,
    String? patientId,
    String? patientName,
    DateTime? dateTime,
    String? consultationType,
    String? status,
    String? notes,
    int? duration,
    String? meetingLink,
  }) {
    return Appointment(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      dateTime: dateTime ?? this.dateTime,
      consultationType: consultationType ?? this.consultationType,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      duration: duration ?? this.duration,
      meetingLink: meetingLink ?? this.meetingLink,
    );
  }

  bool get isOnline => consultationType.toLowerCase() == 'online';
  bool get isCompleted => status.toLowerCase() == 'completed';
  bool get isUpcoming => dateTime.isAfter(DateTime.now()) && status.toLowerCase() == 'scheduled';
}