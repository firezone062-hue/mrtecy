import 'package:freezed_annotation/freezed_annotation.dart';

part 'drug.freezed.dart';
part 'drug.g.dart';

@freezed
abstract class Drug with _$Drug {
  const factory Drug({
    required String id,
    required String name,
    String? strength,
    String? form,
  }) = _Drug;

  factory Drug.fromJson(Map<String, dynamic> json) => _$DrugFromJson(json);
}