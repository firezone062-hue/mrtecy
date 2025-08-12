// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lab_report.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LabReport {

 String get id; String get patientId; String get title; DateTime get date; String get summary;
/// Create a copy of LabReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LabReportCopyWith<LabReport> get copyWith => _$LabReportCopyWithImpl<LabReport>(this as LabReport, _$identity);

  /// Serializes this LabReport to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LabReport&&(identical(other.id, id) || other.id == id)&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.title, title) || other.title == title)&&(identical(other.date, date) || other.date == date)&&(identical(other.summary, summary) || other.summary == summary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,patientId,title,date,summary);

@override
String toString() {
  return 'LabReport(id: $id, patientId: $patientId, title: $title, date: $date, summary: $summary)';
}


}

/// @nodoc
abstract mixin class $LabReportCopyWith<$Res>  {
  factory $LabReportCopyWith(LabReport value, $Res Function(LabReport) _then) = _$LabReportCopyWithImpl;
@useResult
$Res call({
 String id, String patientId, String title, DateTime date, String summary
});




}
/// @nodoc
class _$LabReportCopyWithImpl<$Res>
    implements $LabReportCopyWith<$Res> {
  _$LabReportCopyWithImpl(this._self, this._then);

  final LabReport _self;
  final $Res Function(LabReport) _then;

/// Create a copy of LabReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? patientId = null,Object? title = null,Object? date = null,Object? summary = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LabReport].
extension LabReportPatterns on LabReport {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LabReport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LabReport() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LabReport value)  $default,){
final _that = this;
switch (_that) {
case _LabReport():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LabReport value)?  $default,){
final _that = this;
switch (_that) {
case _LabReport() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String patientId,  String title,  DateTime date,  String summary)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LabReport() when $default != null:
return $default(_that.id,_that.patientId,_that.title,_that.date,_that.summary);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String patientId,  String title,  DateTime date,  String summary)  $default,) {final _that = this;
switch (_that) {
case _LabReport():
return $default(_that.id,_that.patientId,_that.title,_that.date,_that.summary);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String patientId,  String title,  DateTime date,  String summary)?  $default,) {final _that = this;
switch (_that) {
case _LabReport() when $default != null:
return $default(_that.id,_that.patientId,_that.title,_that.date,_that.summary);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LabReport implements LabReport {
  const _LabReport({required this.id, required this.patientId, required this.title, required this.date, required this.summary});
  factory _LabReport.fromJson(Map<String, dynamic> json) => _$LabReportFromJson(json);

@override final  String id;
@override final  String patientId;
@override final  String title;
@override final  DateTime date;
@override final  String summary;

/// Create a copy of LabReport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LabReportCopyWith<_LabReport> get copyWith => __$LabReportCopyWithImpl<_LabReport>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LabReportToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LabReport&&(identical(other.id, id) || other.id == id)&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.title, title) || other.title == title)&&(identical(other.date, date) || other.date == date)&&(identical(other.summary, summary) || other.summary == summary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,patientId,title,date,summary);

@override
String toString() {
  return 'LabReport(id: $id, patientId: $patientId, title: $title, date: $date, summary: $summary)';
}


}

/// @nodoc
abstract mixin class _$LabReportCopyWith<$Res> implements $LabReportCopyWith<$Res> {
  factory _$LabReportCopyWith(_LabReport value, $Res Function(_LabReport) _then) = __$LabReportCopyWithImpl;
@override @useResult
$Res call({
 String id, String patientId, String title, DateTime date, String summary
});




}
/// @nodoc
class __$LabReportCopyWithImpl<$Res>
    implements _$LabReportCopyWith<$Res> {
  __$LabReportCopyWithImpl(this._self, this._then);

  final _LabReport _self;
  final $Res Function(_LabReport) _then;

/// Create a copy of LabReport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? patientId = null,Object? title = null,Object? date = null,Object? summary = null,}) {
  return _then(_LabReport(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
