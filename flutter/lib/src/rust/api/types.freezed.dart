// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'types.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Outcome {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Outcome);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Outcome()';
}


}

/// @nodoc
class $OutcomeCopyWith<$Res>  {
$OutcomeCopyWith(Outcome _, $Res Function(Outcome) __);
}


/// Adds pattern-matching-related methods to [Outcome].
extension OutcomePatterns on Outcome {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( Outcome_Completed value)?  completed,TResult Function( Outcome_Skipped value)?  skipped,TResult Function( Outcome_Failed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case Outcome_Completed() when completed != null:
return completed(_that);case Outcome_Skipped() when skipped != null:
return skipped(_that);case Outcome_Failed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( Outcome_Completed value)  completed,required TResult Function( Outcome_Skipped value)  skipped,required TResult Function( Outcome_Failed value)  failed,}){
final _that = this;
switch (_that) {
case Outcome_Completed():
return completed(_that);case Outcome_Skipped():
return skipped(_that);case Outcome_Failed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( Outcome_Completed value)?  completed,TResult? Function( Outcome_Skipped value)?  skipped,TResult? Function( Outcome_Failed value)?  failed,}){
final _that = this;
switch (_that) {
case Outcome_Completed() when completed != null:
return completed(_that);case Outcome_Skipped() when skipped != null:
return skipped(_that);case Outcome_Failed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  completed,TResult Function( String field0)?  skipped,TResult Function( String field0)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case Outcome_Completed() when completed != null:
return completed();case Outcome_Skipped() when skipped != null:
return skipped(_that.field0);case Outcome_Failed() when failed != null:
return failed(_that.field0);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  completed,required TResult Function( String field0)  skipped,required TResult Function( String field0)  failed,}) {final _that = this;
switch (_that) {
case Outcome_Completed():
return completed();case Outcome_Skipped():
return skipped(_that.field0);case Outcome_Failed():
return failed(_that.field0);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  completed,TResult? Function( String field0)?  skipped,TResult? Function( String field0)?  failed,}) {final _that = this;
switch (_that) {
case Outcome_Completed() when completed != null:
return completed();case Outcome_Skipped() when skipped != null:
return skipped(_that.field0);case Outcome_Failed() when failed != null:
return failed(_that.field0);case _:
  return null;

}
}

}

/// @nodoc


class Outcome_Completed extends Outcome {
  const Outcome_Completed(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Outcome_Completed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Outcome.completed()';
}


}




/// @nodoc


class Outcome_Skipped extends Outcome {
  const Outcome_Skipped(this.field0): super._();
  

 final  String field0;

/// Create a copy of Outcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Outcome_SkippedCopyWith<Outcome_Skipped> get copyWith => _$Outcome_SkippedCopyWithImpl<Outcome_Skipped>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Outcome_Skipped&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'Outcome.skipped(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $Outcome_SkippedCopyWith<$Res> implements $OutcomeCopyWith<$Res> {
  factory $Outcome_SkippedCopyWith(Outcome_Skipped value, $Res Function(Outcome_Skipped) _then) = _$Outcome_SkippedCopyWithImpl;
@useResult
$Res call({
 String field0
});




}
/// @nodoc
class _$Outcome_SkippedCopyWithImpl<$Res>
    implements $Outcome_SkippedCopyWith<$Res> {
  _$Outcome_SkippedCopyWithImpl(this._self, this._then);

  final Outcome_Skipped _self;
  final $Res Function(Outcome_Skipped) _then;

/// Create a copy of Outcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(Outcome_Skipped(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class Outcome_Failed extends Outcome {
  const Outcome_Failed(this.field0): super._();
  

 final  String field0;

/// Create a copy of Outcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Outcome_FailedCopyWith<Outcome_Failed> get copyWith => _$Outcome_FailedCopyWithImpl<Outcome_Failed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Outcome_Failed&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'Outcome.failed(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $Outcome_FailedCopyWith<$Res> implements $OutcomeCopyWith<$Res> {
  factory $Outcome_FailedCopyWith(Outcome_Failed value, $Res Function(Outcome_Failed) _then) = _$Outcome_FailedCopyWithImpl;
@useResult
$Res call({
 String field0
});




}
/// @nodoc
class _$Outcome_FailedCopyWithImpl<$Res>
    implements $Outcome_FailedCopyWith<$Res> {
  _$Outcome_FailedCopyWithImpl(this._self, this._then);

  final Outcome_Failed _self;
  final $Res Function(Outcome_Failed) _then;

/// Create a copy of Outcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(Outcome_Failed(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ScanStatus {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanStatus);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ScanStatus()';
}


}

/// @nodoc
class $ScanStatusCopyWith<$Res>  {
$ScanStatusCopyWith(ScanStatus _, $Res Function(ScanStatus) __);
}


/// Adds pattern-matching-related methods to [ScanStatus].
extension ScanStatusPatterns on ScanStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ScanStatus_Completed value)?  completed,TResult Function( ScanStatus_Cancelled value)?  cancelled,TResult Function( ScanStatus_Failed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ScanStatus_Completed() when completed != null:
return completed(_that);case ScanStatus_Cancelled() when cancelled != null:
return cancelled(_that);case ScanStatus_Failed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ScanStatus_Completed value)  completed,required TResult Function( ScanStatus_Cancelled value)  cancelled,required TResult Function( ScanStatus_Failed value)  failed,}){
final _that = this;
switch (_that) {
case ScanStatus_Completed():
return completed(_that);case ScanStatus_Cancelled():
return cancelled(_that);case ScanStatus_Failed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ScanStatus_Completed value)?  completed,TResult? Function( ScanStatus_Cancelled value)?  cancelled,TResult? Function( ScanStatus_Failed value)?  failed,}){
final _that = this;
switch (_that) {
case ScanStatus_Completed() when completed != null:
return completed(_that);case ScanStatus_Cancelled() when cancelled != null:
return cancelled(_that);case ScanStatus_Failed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  completed,TResult Function()?  cancelled,TResult Function( String field0)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ScanStatus_Completed() when completed != null:
return completed();case ScanStatus_Cancelled() when cancelled != null:
return cancelled();case ScanStatus_Failed() when failed != null:
return failed(_that.field0);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  completed,required TResult Function()  cancelled,required TResult Function( String field0)  failed,}) {final _that = this;
switch (_that) {
case ScanStatus_Completed():
return completed();case ScanStatus_Cancelled():
return cancelled();case ScanStatus_Failed():
return failed(_that.field0);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  completed,TResult? Function()?  cancelled,TResult? Function( String field0)?  failed,}) {final _that = this;
switch (_that) {
case ScanStatus_Completed() when completed != null:
return completed();case ScanStatus_Cancelled() when cancelled != null:
return cancelled();case ScanStatus_Failed() when failed != null:
return failed(_that.field0);case _:
  return null;

}
}

}

/// @nodoc


class ScanStatus_Completed extends ScanStatus {
  const ScanStatus_Completed(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanStatus_Completed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ScanStatus.completed()';
}


}




/// @nodoc


class ScanStatus_Cancelled extends ScanStatus {
  const ScanStatus_Cancelled(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanStatus_Cancelled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ScanStatus.cancelled()';
}


}




/// @nodoc


class ScanStatus_Failed extends ScanStatus {
  const ScanStatus_Failed(this.field0): super._();
  

 final  String field0;

/// Create a copy of ScanStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScanStatus_FailedCopyWith<ScanStatus_Failed> get copyWith => _$ScanStatus_FailedCopyWithImpl<ScanStatus_Failed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanStatus_Failed&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'ScanStatus.failed(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $ScanStatus_FailedCopyWith<$Res> implements $ScanStatusCopyWith<$Res> {
  factory $ScanStatus_FailedCopyWith(ScanStatus_Failed value, $Res Function(ScanStatus_Failed) _then) = _$ScanStatus_FailedCopyWithImpl;
@useResult
$Res call({
 String field0
});




}
/// @nodoc
class _$ScanStatus_FailedCopyWithImpl<$Res>
    implements $ScanStatus_FailedCopyWith<$Res> {
  _$ScanStatus_FailedCopyWithImpl(this._self, this._then);

  final ScanStatus_Failed _self;
  final $Res Function(ScanStatus_Failed) _then;

/// Create a copy of ScanStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(ScanStatus_Failed(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
