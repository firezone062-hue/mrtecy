// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Note _$NoteFromJson(Map<String, dynamic> json) => _Note(
  id: json['id'] as String,
  patientId: json['patientId'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  author: json['author'] as String,
  text: json['text'] as String,
);

Map<String, dynamic> _$NoteToJson(_Note instance) => <String, dynamic>{
  'id': instance.id,
  'patientId': instance.patientId,
  'createdAt': instance.createdAt.toIso8601String(),
  'author': instance.author,
  'text': instance.text,
};
