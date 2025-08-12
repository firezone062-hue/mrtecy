// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Appointment _$AppointmentFromJson(Map<String, dynamic> json) => _Appointment(
  id: json['id'] as String,
  patientId: json['patientId'] as String,
  start: DateTime.parse(json['start'] as String),
  end: DateTime.parse(json['end'] as String),
  type: $enumDecode(_$ConsultationTypeEnumMap, json['type']),
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$AppointmentToJson(_Appointment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'patientId': instance.patientId,
      'start': instance.start.toIso8601String(),
      'end': instance.end.toIso8601String(),
      'type': _$ConsultationTypeEnumMap[instance.type]!,
      'notes': instance.notes,
    };

const _$ConsultationTypeEnumMap = {
  ConsultationType.online: 'online',
  ConsultationType.offline: 'offline',
};
