// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'duplicates.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DuplicateEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DuplicateEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DuplicateEvent()';
}


}

/// @nodoc
class $DuplicateEventCopyWith<$Res>  {
$DuplicateEventCopyWith(DuplicateEvent _, $Res Function(DuplicateEvent) __);
}


/// Adds pattern-matching-related methods to [DuplicateEvent].
extension DuplicateEventPatterns on DuplicateEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DuplicateEvent_Progress value)?  progress,TResult Function( DuplicateEvent_Done value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DuplicateEvent_Progress() when progress != null:
return progress(_that);case DuplicateEvent_Done() when done != null:
return done(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DuplicateEvent_Progress value)  progress,required TResult Function( DuplicateEvent_Done value)  done,}){
final _that = this;
switch (_that) {
case DuplicateEvent_Progress():
return progress(_that);case DuplicateEvent_Done():
return done(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DuplicateEvent_Progress value)?  progress,TResult? Function( DuplicateEvent_Done value)?  done,}){
final _that = this;
switch (_that) {
case DuplicateEvent_Progress() when progress != null:
return progress(_that);case DuplicateEvent_Done() when done != null:
return done(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String stage,  PlatformInt64 done)?  progress,TResult Function( DuplicateResult field0)?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DuplicateEvent_Progress() when progress != null:
return progress(_that.stage,_that.done);case DuplicateEvent_Done() when done != null:
return done(_that.field0);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String stage,  PlatformInt64 done)  progress,required TResult Function( DuplicateResult field0)  done,}) {final _that = this;
switch (_that) {
case DuplicateEvent_Progress():
return progress(_that.stage,_that.done);case DuplicateEvent_Done():
return done(_that.field0);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String stage,  PlatformInt64 done)?  progress,TResult? Function( DuplicateResult field0)?  done,}) {final _that = this;
switch (_that) {
case DuplicateEvent_Progress() when progress != null:
return progress(_that.stage,_that.done);case DuplicateEvent_Done() when done != null:
return done(_that.field0);case _:
  return null;

}
}

}

/// @nodoc


class DuplicateEvent_Progress extends DuplicateEvent {
  const DuplicateEvent_Progress({required this.stage, required this.done}): super._();
  

 final  String stage;
 final  PlatformInt64 done;

/// Create a copy of DuplicateEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DuplicateEvent_ProgressCopyWith<DuplicateEvent_Progress> get copyWith => _$DuplicateEvent_ProgressCopyWithImpl<DuplicateEvent_Progress>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DuplicateEvent_Progress&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.done, done) || other.done == done));
}


@override
int get hashCode {
    return Object.hash(runtimeType,stage,done);
}

@override
String toString() {
    return 'DuplicateEvent.progress(stage: $stage, done: $done)';
}


}

/// @nodoc
abstract mixin class $DuplicateEvent_ProgressCopyWith<$Res> implements $DuplicateEventCopyWith<$Res> {
  factory $DuplicateEvent_ProgressCopyWith(DuplicateEvent_Progress value, $Res Function(DuplicateEvent_Progress) _then) = _$DuplicateEvent_ProgressCopyWithImpl;
@useResult
$Res call({
 String stage, PlatformInt64 done
});




}
/// @nodoc
class _$DuplicateEvent_ProgressCopyWithImpl<$Res>
    implements $DuplicateEvent_ProgressCopyWith<$Res> {
  _$DuplicateEvent_ProgressCopyWithImpl(this._self, this._then);

  final DuplicateEvent_Progress _self;
  final $Res Function(DuplicateEvent_Progress) _then;

/// Create a copy of DuplicateEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? stage = null,Object? done = null,}) {
  return _then(DuplicateEvent_Progress(
stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as String,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as PlatformInt64,
  ));
}


}

/// @nodoc


class DuplicateEvent_Done extends DuplicateEvent {
  const DuplicateEvent_Done(this.field0): super._();
  

 final  DuplicateResult field0;

/// Create a copy of DuplicateEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DuplicateEvent_DoneCopyWith<DuplicateEvent_Done> get copyWith => _$DuplicateEvent_DoneCopyWithImpl<DuplicateEvent_Done>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DuplicateEvent_Done&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'DuplicateEvent.done(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $DuplicateEvent_DoneCopyWith<$Res> implements $DuplicateEventCopyWith<$Res> {
  factory $DuplicateEvent_DoneCopyWith(DuplicateEvent_Done value, $Res Function(DuplicateEvent_Done) _then) = _$DuplicateEvent_DoneCopyWithImpl;
@useResult
$Res call({
 DuplicateResult field0
});




}
/// @nodoc
class _$DuplicateEvent_DoneCopyWithImpl<$Res>
    implements $DuplicateEvent_DoneCopyWith<$Res> {
  _$DuplicateEvent_DoneCopyWithImpl(this._self, this._then);

  final DuplicateEvent_Done _self;
  final $Res Function(DuplicateEvent_Done) _then;

/// Create a copy of DuplicateEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(DuplicateEvent_Done(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as DuplicateResult,
  ));
}


}

// dart format on
