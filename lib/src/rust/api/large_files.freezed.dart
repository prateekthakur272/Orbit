// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'large_files.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LargeEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LargeEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LargeEvent()';
}


}

/// @nodoc
class $LargeEventCopyWith<$Res>  {
$LargeEventCopyWith(LargeEvent _, $Res Function(LargeEvent) __);
}


/// Adds pattern-matching-related methods to [LargeEvent].
extension LargeEventPatterns on LargeEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LargeEvent_Progress value)?  progress,TResult Function( LargeEvent_Done value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LargeEvent_Progress() when progress != null:
return progress(_that);case LargeEvent_Done() when done != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LargeEvent_Progress value)  progress,required TResult Function( LargeEvent_Done value)  done,}){
final _that = this;
switch (_that) {
case LargeEvent_Progress():
return progress(_that);case LargeEvent_Done():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LargeEvent_Progress value)?  progress,TResult? Function( LargeEvent_Done value)?  done,}){
final _that = this;
switch (_that) {
case LargeEvent_Progress() when progress != null:
return progress(_that);case LargeEvent_Done() when done != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( PlatformInt64 filesExamined,  PlatformInt64 bytesExamined,  String currentFolder)?  progress,TResult Function( LargeResult field0)?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LargeEvent_Progress() when progress != null:
return progress(_that.filesExamined,_that.bytesExamined,_that.currentFolder);case LargeEvent_Done() when done != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( PlatformInt64 filesExamined,  PlatformInt64 bytesExamined,  String currentFolder)  progress,required TResult Function( LargeResult field0)  done,}) {final _that = this;
switch (_that) {
case LargeEvent_Progress():
return progress(_that.filesExamined,_that.bytesExamined,_that.currentFolder);case LargeEvent_Done():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( PlatformInt64 filesExamined,  PlatformInt64 bytesExamined,  String currentFolder)?  progress,TResult? Function( LargeResult field0)?  done,}) {final _that = this;
switch (_that) {
case LargeEvent_Progress() when progress != null:
return progress(_that.filesExamined,_that.bytesExamined,_that.currentFolder);case LargeEvent_Done() when done != null:
return done(_that.field0);case _:
  return null;

}
}

}

/// @nodoc


class LargeEvent_Progress extends LargeEvent {
  const LargeEvent_Progress({required this.filesExamined, required this.bytesExamined, required this.currentFolder}): super._();
  

 final  PlatformInt64 filesExamined;
 final  PlatformInt64 bytesExamined;
 final  String currentFolder;

/// Create a copy of LargeEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LargeEvent_ProgressCopyWith<LargeEvent_Progress> get copyWith => _$LargeEvent_ProgressCopyWithImpl<LargeEvent_Progress>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LargeEvent_Progress&&(identical(other.filesExamined, filesExamined) || other.filesExamined == filesExamined)&&(identical(other.bytesExamined, bytesExamined) || other.bytesExamined == bytesExamined)&&(identical(other.currentFolder, currentFolder) || other.currentFolder == currentFolder));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filesExamined,bytesExamined,currentFolder);
}

@override
String toString() {
    return 'LargeEvent.progress(filesExamined: $filesExamined, bytesExamined: $bytesExamined, currentFolder: $currentFolder)';
}


}

/// @nodoc
abstract mixin class $LargeEvent_ProgressCopyWith<$Res> implements $LargeEventCopyWith<$Res> {
  factory $LargeEvent_ProgressCopyWith(LargeEvent_Progress value, $Res Function(LargeEvent_Progress) _then) = _$LargeEvent_ProgressCopyWithImpl;
@useResult
$Res call({
 PlatformInt64 filesExamined, PlatformInt64 bytesExamined, String currentFolder
});




}
/// @nodoc
class _$LargeEvent_ProgressCopyWithImpl<$Res>
    implements $LargeEvent_ProgressCopyWith<$Res> {
  _$LargeEvent_ProgressCopyWithImpl(this._self, this._then);

  final LargeEvent_Progress _self;
  final $Res Function(LargeEvent_Progress) _then;

/// Create a copy of LargeEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? filesExamined = null,Object? bytesExamined = null,Object? currentFolder = null,}) {
  return _then(LargeEvent_Progress(
filesExamined: null == filesExamined ? _self.filesExamined : filesExamined // ignore: cast_nullable_to_non_nullable
as PlatformInt64,bytesExamined: null == bytesExamined ? _self.bytesExamined : bytesExamined // ignore: cast_nullable_to_non_nullable
as PlatformInt64,currentFolder: null == currentFolder ? _self.currentFolder : currentFolder // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class LargeEvent_Done extends LargeEvent {
  const LargeEvent_Done(this.field0): super._();
  

 final  LargeResult field0;

/// Create a copy of LargeEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LargeEvent_DoneCopyWith<LargeEvent_Done> get copyWith => _$LargeEvent_DoneCopyWithImpl<LargeEvent_Done>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LargeEvent_Done&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'LargeEvent.done(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $LargeEvent_DoneCopyWith<$Res> implements $LargeEventCopyWith<$Res> {
  factory $LargeEvent_DoneCopyWith(LargeEvent_Done value, $Res Function(LargeEvent_Done) _then) = _$LargeEvent_DoneCopyWithImpl;
@useResult
$Res call({
 LargeResult field0
});




}
/// @nodoc
class _$LargeEvent_DoneCopyWithImpl<$Res>
    implements $LargeEvent_DoneCopyWith<$Res> {
  _$LargeEvent_DoneCopyWithImpl(this._self, this._then);

  final LargeEvent_Done _self;
  final $Res Function(LargeEvent_Done) _then;

/// Create a copy of LargeEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(LargeEvent_Done(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as LargeResult,
  ));
}


}

// dart format on
