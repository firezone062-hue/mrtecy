// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lab_report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LabReport _$LabReportFromJson(Map<String, dynamic> json) => _LabReport(
  id: json['id'] as String,
  patientId: json['patientId'] as String,
  title: json['title'] as String,
  date: DateTime.parse(json['date'] as String),
  summary: json['summary'] as String,
);

Map<String, dynamic> _$LabReportToJson(_LabReport instance) =>
    <String, dynamic>{
      'id': instance.id,
      'patientId': instance.patientId,
      'title': instance.title,
      'date': instance.date.toIso8601String(),
      'summary': instance.summary,
    };
