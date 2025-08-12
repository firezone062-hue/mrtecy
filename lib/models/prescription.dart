class Prescription {
  final String id;
  final String patientId;
  final String doctorId;
  final String doctorName;
  final DateTime dateIssued;
  final List<PrescriptionItem> medications;
  final String status; // 'Draft', 'Issued', 'Sent to Pharmacy', 'Filled'
  final String? notes;
  final String? digitalSignature;
  final String? pharmacyId;
  final List<LabTest> recommendedLabTests;
  final DateTime? expiryDate;

  Prescription({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.doctorName,
    required this.dateIssued,
    required this.medications,
    required this.status,
    this.notes,
    this.digitalSignature,
    this.pharmacyId,
    required this.recommendedLabTests,
    this.expiryDate,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) {
    return Prescription(
      id: json['id'],
      patientId: json['patientId'],
      doctorId: json['doctorId'],
      doctorName: json['doctorName'],
      dateIssued: DateTime.parse(json['dateIssued']),
      medications: (json['medications'] as List<dynamic>)
          .map((e) => PrescriptionItem.fromJson(e))
          .toList(),
      status: json['status'],
      notes: json['notes'],
      digitalSignature: json['digitalSignature'],
      pharmacyId: json['pharmacyId'],
      recommendedLabTests: (json['recommendedLabTests'] as List<dynamic>?)
          ?.map((e) => LabTest.fromJson(e))
          .toList() ?? [],
      expiryDate: json['expiryDate'] != null ? DateTime.parse(json['expiryDate']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'dateIssued': dateIssued.toIso8601String(),
      'medications': medications.map((e) => e.toJson()).toList(),
      'status': status,
      'notes': notes,
      'digitalSignature': digitalSignature,
      'pharmacyId': pharmacyId,
      'recommendedLabTests': recommendedLabTests.map((e) => e.toJson()).toList(),
      'expiryDate': expiryDate?.toIso8601String(),
    };
  }

  bool get isSigned => digitalSignature != null && digitalSignature!.isNotEmpty;
  bool get isExpired => expiryDate != null && DateTime.now().isAfter(expiryDate!);
  bool get canBeFilled => isSigned && !isExpired && status == 'Issued';
}

class PrescriptionItem {
  final String id;
  final String drugId;
  final String drugName;
  final String dosage;
  final String frequency;
  final int duration; // in days
  final String instructions;
  final int quantity;
  final String? genericName;
  final String? manufacturer;
  final double? price;

  PrescriptionItem({
    required this.id,
    required this.drugId,
    required this.drugName,
    required this.dosage,
    required this.frequency,
    required this.duration,
    required this.instructions,
    required this.quantity,
    this.genericName,
    this.manufacturer,
    this.price,
  });

  factory PrescriptionItem.fromJson(Map<String, dynamic> json) {
    return PrescriptionItem(
      id: json['id'],
      drugId: json['drugId'],
      drugName: json['drugName'],
      dosage: json['dosage'],
      frequency: json['frequency'],
      duration: json['duration'],
      instructions: json['instructions'],
      quantity: json['quantity'],
      genericName: json['genericName'],
      manufacturer: json['manufacturer'],
      price: json['price']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'drugId': drugId,
      'drugName': drugName,
      'dosage': dosage,
      'frequency': frequency,
      'duration': duration,
      'instructions': instructions,
      'quantity': quantity,
      'genericName': genericName,
      'manufacturer': manufacturer,
      'price': price,
    };
  }
}

class LabTest {
  final String id;
  final String testName;
  final String category;
  final String? reason;
  final bool isUrgent;
  final String? instructions;

  LabTest({
    required this.id,
    required this.testName,
    required this.category,
    this.reason,
    this.isUrgent = false,
    this.instructions,
  });

  factory LabTest.fromJson(Map<String, dynamic> json) {
    return LabTest(
      id: json['id'],
      testName: json['testName'],
      category: json['category'],
      reason: json['reason'],
      isUrgent: json['isUrgent'] ?? false,
      instructions: json['instructions'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'testName': testName,
      'category': category,
      'reason': reason,
      'isUrgent': isUrgent,
      'instructions': instructions,
    };
  }
}

class Drug {
  final String id;
  final String name;
  final String genericName;
  final String category;
  final List<String> dosages;
  final List<String> frequencies;
  final String? contraindications;
  final String? sideEffects;
  final String? manufacturer;
  final double? price;

  Drug({
    required this.id,
    required this.name,
    required this.genericName,
    required this.category,
    required this.dosages,
    required this.frequencies,
    this.contraindications,
    this.sideEffects,
    this.manufacturer,
    this.price,
  });

  factory Drug.fromJson(Map<String, dynamic> json) {
    return Drug(
      id: json['id'],
      name: json['name'],
      genericName: json['genericName'],
      category: json['category'],
      dosages: List<String>.from(json['dosages'] ?? []),
      frequencies: List<String>.from(json['frequencies'] ?? []),
      contraindications: json['contraindications'],
      sideEffects: json['sideEffects'],
      manufacturer: json['manufacturer'],
      price: json['price']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'genericName': genericName,
      'category': category,
      'dosages': dosages,
      'frequencies': frequencies,
      'contraindications': contraindications,
      'sideEffects': sideEffects,
      'manufacturer': manufacturer,
      'price': price,
    };
  }
}