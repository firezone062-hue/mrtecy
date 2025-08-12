import 'package:freezed_annotation/freezed_annotation.dart';

part 'prescription.freezed.dart';
part 'prescription.g.dart';

@freezed
abstract class PrescriptionItem with _$PrescriptionItem {
  const factory PrescriptionItem({
    required String drugId,
    required String drugName,
    required String dosage,
    required String frequency,
    required int durationDays,
    String? instructions,
  }) = _PrescriptionItem;

  factory PrescriptionItem.fromJson(Map<String, dynamic> json) => _$PrescriptionItemFromJson(json);
}

@freezed
abstract class Prescription with _$Prescription {
  const factory Prescription({
    required String id,
    required String patientId,
    required DateTime date,
    required List<PrescriptionItem> items,
    String? signatureBase64,
    String? notes,
  }) = _Prescription;

  factory Prescription.fromJson(Map<String, dynamic> json) => _$PrescriptionFromJson(json);
}