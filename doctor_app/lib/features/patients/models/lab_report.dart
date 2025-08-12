import 'package:freezed_annotation/freezed_annotation.dart';

part 'lab_report.freezed.dart';
part 'lab_report.g.dart';

@freezed
abstract class LabReport with _$LabReport {
  const factory LabReport({
    required String id,
    required String patientId,
    required String title,
    required DateTime date,
    required String summary,
  }) = _LabReport;

  factory LabReport.fromJson(Map<String, dynamic> json) => _$LabReportFromJson(json);
}