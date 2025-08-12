// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prescription.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PrescriptionItem _$PrescriptionItemFromJson(Map<String, dynamic> json) =>
    _PrescriptionItem(
      drugId: json['drugId'] as String,
      drugName: json['drugName'] as String,
      dosage: json['dosage'] as String,
      frequency: json['frequency'] as String,
      durationDays: (json['durationDays'] as num).toInt(),
      instructions: json['instructions'] as String?,
    );

Map<String, dynamic> _$PrescriptionItemToJson(_PrescriptionItem instance) =>
    <String, dynamic>{
      'drugId': instance.drugId,
      'drugName': instance.drugName,
      'dosage': instance.dosage,
      'frequency': instance.frequency,
      'durationDays': instance.durationDays,
      'instructions': instance.instructions,
    };

_Prescription _$PrescriptionFromJson(Map<String, dynamic> json) =>
    _Prescription(
      id: json['id'] as String,
      patientId: json['patientId'] as String,
      date: DateTime.parse(json['date'] as String),
      items: (json['items'] as List<dynamic>)
          .map((e) => PrescriptionItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      signatureBase64: json['signatureBase64'] as String?,
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$PrescriptionToJson(_Prescription instance) =>
    <String, dynamic>{
      'id': instance.id,
      'patientId': instance.patientId,
      'date': instance.date.toIso8601String(),
      'items': instance.items,
      'signatureBase64': instance.signatureBase64,
      'notes': instance.notes,
    };
