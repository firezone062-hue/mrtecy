// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'drug.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Drug _$DrugFromJson(Map<String, dynamic> json) => _Drug(
  id: json['id'] as String,
  name: json['name'] as String,
  strength: json['strength'] as String?,
  form: json['form'] as String?,
);

Map<String, dynamic> _$DrugToJson(_Drug instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'strength': instance.strength,
  'form': instance.form,
};
