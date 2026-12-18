// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'photos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PhotoEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhotoEvent()';
}


}

/// @nodoc
class $PhotoEventCopyWith<$Res>  {
$PhotoEventCopyWith(PhotoEvent _, $Res Function(PhotoEvent) __);
}


/// Adds pattern-matching-related methods to [PhotoEvent].
extension PhotoEventPatterns on PhotoEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PhotoEvent_Progress value)?  progress,TResult Function( PhotoEvent_Done value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PhotoEvent_Progress() when progress != null:
return progress(_that);case PhotoEvent_Done() when done != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PhotoEvent_Progress value)  progress,required TResult Function( PhotoEvent_Done value)  done,}){
final _that = this;
switch (_that) {
case PhotoEvent_Progress():
return progress(_that);case PhotoEvent_Done():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PhotoEvent_Progress value)?  progress,TResult? Function( PhotoEvent_Done value)?  done,}){
final _that = this;
switch (_that) {
case PhotoEvent_Progress() when progress != null:
return progress(_that);case PhotoEvent_Done() when done != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( PlatformInt64 done,  PlatformInt64 total)?  progress,TResult Function( PhotoResult field0)?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PhotoEvent_Progress() when progress != null:
return progress(_that.done,_that.total);case PhotoEvent_Done() when done != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( PlatformInt64 done,  PlatformInt64 total)  progress,required TResult Function( PhotoResult field0)  done,}) {final _that = this;
switch (_that) {
case PhotoEvent_Progress():
return progress(_that.done,_that.total);case PhotoEvent_Done():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( PlatformInt64 done,  PlatformInt64 total)?  progress,TResult? Function( PhotoResult field0)?  done,}) {final _that = this;
switch (_that) {
case PhotoEvent_Progress() when progress != null:
return progress(_that.done,_that.total);case PhotoEvent_Done() when done != null:
return done(_that.field0);case _:
  return null;

}
}

}

/// @nodoc


class PhotoEvent_Progress extends PhotoEvent {
  const PhotoEvent_Progress({required this.done, required this.total}): super._();
  

 final  PlatformInt64 done;
 final  PlatformInt64 total;

/// Create a copy of PhotoEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoEvent_ProgressCopyWith<PhotoEvent_Progress> get copyWith => _$PhotoEvent_ProgressCopyWithImpl<PhotoEvent_Progress>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoEvent_Progress&&(identical(other.done, done) || other.done == done)&&(identical(other.total, total) || other.total == total));
}


@override
int get hashCode {
    return Object.hash(runtimeType,done,total);
}

@override
String toString() {
    return 'PhotoEvent.progress(done: $done, total: $total)';
}


}

/// @nodoc
abstract mixin class $PhotoEvent_ProgressCopyWith<$Res> implements $PhotoEventCopyWith<$Res> {
  factory $PhotoEvent_ProgressCopyWith(PhotoEvent_Progress value, $Res Function(PhotoEvent_Progress) _then) = _$PhotoEvent_ProgressCopyWithImpl;
@useResult
$Res call({
 PlatformInt64 done, PlatformInt64 total
});




}
/// @nodoc
class _$PhotoEvent_ProgressCopyWithImpl<$Res>
    implements $PhotoEvent_ProgressCopyWith<$Res> {
  _$PhotoEvent_ProgressCopyWithImpl(this._self, this._then);

  final PhotoEvent_Progress _self;
  final $Res Function(PhotoEvent_Progress) _then;

/// Create a copy of PhotoEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? done = null,Object? total = null,}) {
  return _then(PhotoEvent_Progress(
done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as PlatformInt64,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as PlatformInt64,
  ));
}


}

/// @nodoc


class PhotoEvent_Done extends PhotoEvent {
  const PhotoEvent_Done(this.field0): super._();
  

 final  PhotoResult field0;

/// Create a copy of PhotoEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoEvent_DoneCopyWith<PhotoEvent_Done> get copyWith => _$PhotoEvent_DoneCopyWithImpl<PhotoEvent_Done>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoEvent_Done&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'PhotoEvent.done(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $PhotoEvent_DoneCopyWith<$Res> implements $PhotoEventCopyWith<$Res> {
  factory $PhotoEvent_DoneCopyWith(PhotoEvent_Done value, $Res Function(PhotoEvent_Done) _then) = _$PhotoEvent_DoneCopyWithImpl;
@useResult
$Res call({
 PhotoResult field0
});




}
/// @nodoc
class _$PhotoEvent_DoneCopyWithImpl<$Res>
    implements $PhotoEvent_DoneCopyWith<$Res> {
  _$PhotoEvent_DoneCopyWithImpl(this._self, this._then);

  final PhotoEvent_Done _self;
  final $Res Function(PhotoEvent_Done) _then;

/// Create a copy of PhotoEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(PhotoEvent_Done(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as PhotoResult,
  ));
}


}

// dart format on
