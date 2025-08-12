class Patient {
  final String id;
  final String firstName;
  final String lastName;
  final DateTime dateOfBirth;
  final String gender;
  final String phoneNumber;
  final String email;
  final String address;
  final String emergencyContact;
  final String bloodType;
  final List<String> allergies;
  final List<MedicalHistory> medicalHistory;
  final List<String> currentMedications;
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  Patient({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
    required this.gender,
    required this.phoneNumber,
    required this.email,
    required this.address,
    required this.emergencyContact,
    required this.bloodType,
    required this.allergies,
    required this.medicalHistory,
    required this.currentMedications,
    this.profileImageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      dateOfBirth: DateTime.parse(json['dateOfBirth']),
      gender: json['gender'],
      phoneNumber: json['phoneNumber'],
      email: json['email'],
      address: json['address'],
      emergencyContact: json['emergencyContact'],
      bloodType: json['bloodType'],
      allergies: List<String>.from(json['allergies'] ?? []),
      medicalHistory: (json['medicalHistory'] as List<dynamic>?)
          ?.map((e) => MedicalHistory.fromJson(e))
          .toList() ?? [],
      currentMedications: List<String>.from(json['currentMedications'] ?? []),
      profileImageUrl: json['profileImageUrl'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'gender': gender,
      'phoneNumber': phoneNumber,
      'email': email,
      'address': address,
      'emergencyContact': emergencyContact,
      'bloodType': bloodType,
      'allergies': allergies,
      'medicalHistory': medicalHistory.map((e) => e.toJson()).toList(),
      'currentMedications': currentMedications,
      'profileImageUrl': profileImageUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  String get fullName => '$firstName $lastName';
  
  int get age {
    final now = DateTime.now();
    int age = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month || 
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }

  Patient copyWith({
    String? firstName,
    String? lastName,
    DateTime? dateOfBirth,
    String? gender,
    String? phoneNumber,
    String? email,
    String? address,
    String? emergencyContact,
    String? bloodType,
    List<String>? allergies,
    List<MedicalHistory>? medicalHistory,
    List<String>? currentMedications,
    String? profileImageUrl,
    DateTime? updatedAt,
  }) {
    return Patient(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      address: address ?? this.address,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      bloodType: bloodType ?? this.bloodType,
      allergies: allergies ?? this.allergies,
      medicalHistory: medicalHistory ?? this.medicalHistory,
      currentMedications: currentMedications ?? this.currentMedications,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}

class MedicalHistory {
  final String id;
  final String condition;
  final String description;
  final DateTime diagnosisDate;
  final String severity; // 'Mild', 'Moderate', 'Severe'
  final String status; // 'Active', 'Resolved', 'Chronic'
  final String? treatment;

  MedicalHistory({
    required this.id,
    required this.condition,
    required this.description,
    required this.diagnosisDate,
    required this.severity,
    required this.status,
    this.treatment,
  });

  factory MedicalHistory.fromJson(Map<String, dynamic> json) {
    return MedicalHistory(
      id: json['id'],
      condition: json['condition'],
      description: json['description'],
      diagnosisDate: DateTime.parse(json['diagnosisDate']),
      severity: json['severity'],
      status: json['status'],
      treatment: json['treatment'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'condition': condition,
      'description': description,
      'diagnosisDate': diagnosisDate.toIso8601String(),
      'severity': severity,
      'status': status,
      'treatment': treatment,
    };
  }
}