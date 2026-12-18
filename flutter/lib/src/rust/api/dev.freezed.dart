// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dev.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CleanEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CleanEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CleanEvent()';
}


}

/// @nodoc
class $CleanEventCopyWith<$Res>  {
$CleanEventCopyWith(CleanEvent _, $Res Function(CleanEvent) __);
}


/// Adds pattern-matching-related methods to [CleanEvent].
extension CleanEventPatterns on CleanEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CleanEvent_Progress value)?  progress,TResult Function( CleanEvent_Done value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CleanEvent_Progress() when progress != null:
return progress(_that);case CleanEvent_Done() when done != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CleanEvent_Progress value)  progress,required TResult Function( CleanEvent_Done value)  done,}){
final _that = this;
switch (_that) {
case CleanEvent_Progress():
return progress(_that);case CleanEvent_Done():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CleanEvent_Progress value)?  progress,TResult? Function( CleanEvent_Done value)?  done,}){
final _that = this;
switch (_that) {
case CleanEvent_Progress() when progress != null:
return progress(_that);case CleanEvent_Done() when done != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( PlatformInt64 done,  PlatformInt64 total,  String current)?  progress,TResult Function( List<DevItemResult> field0)?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CleanEvent_Progress() when progress != null:
return progress(_that.done,_that.total,_that.current);case CleanEvent_Done() when done != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( PlatformInt64 done,  PlatformInt64 total,  String current)  progress,required TResult Function( List<DevItemResult> field0)  done,}) {final _that = this;
switch (_that) {
case CleanEvent_Progress():
return progress(_that.done,_that.total,_that.current);case CleanEvent_Done():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( PlatformInt64 done,  PlatformInt64 total,  String current)?  progress,TResult? Function( List<DevItemResult> field0)?  done,}) {final _that = this;
switch (_that) {
case CleanEvent_Progress() when progress != null:
return progress(_that.done,_that.total,_that.current);case CleanEvent_Done() when done != null:
return done(_that.field0);case _:
  return null;

}
}

}

/// @nodoc


class CleanEvent_Progress extends CleanEvent {
  const CleanEvent_Progress({required this.done, required this.total, required this.current}): super._();
  

 final  PlatformInt64 done;
 final  PlatformInt64 total;
 final  String current;

/// Create a copy of CleanEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CleanEvent_ProgressCopyWith<CleanEvent_Progress> get copyWith => _$CleanEvent_ProgressCopyWithImpl<CleanEvent_Progress>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CleanEvent_Progress&&(identical(other.done, done) || other.done == done)&&(identical(other.total, total) || other.total == total)&&(identical(other.current, current) || other.current == current));
}


@override
int get hashCode {
    return Object.hash(runtimeType,done,total,current);
}

@override
String toString() {
    return 'CleanEvent.progress(done: $done, total: $total, current: $current)';
}


}

/// @nodoc
abstract mixin class $CleanEvent_ProgressCopyWith<$Res> implements $CleanEventCopyWith<$Res> {
  factory $CleanEvent_ProgressCopyWith(CleanEvent_Progress value, $Res Function(CleanEvent_Progress) _then) = _$CleanEvent_ProgressCopyWithImpl;
@useResult
$Res call({
 PlatformInt64 done, PlatformInt64 total, String current
});




}
/// @nodoc
class _$CleanEvent_ProgressCopyWithImpl<$Res>
    implements $CleanEvent_ProgressCopyWith<$Res> {
  _$CleanEvent_ProgressCopyWithImpl(this._self, this._then);

  final CleanEvent_Progress _self;
  final $Res Function(CleanEvent_Progress) _then;

/// Create a copy of CleanEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? done = null,Object? total = null,Object? current = null,}) {
  return _then(CleanEvent_Progress(
done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as PlatformInt64,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as PlatformInt64,current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CleanEvent_Done extends CleanEvent {
  const CleanEvent_Done( List<DevItemResult> field0): _field0 = field0,super._();
  

 final  List<DevItemResult> _field0;
 List<DevItemResult> get field0 {
  if (_field0 is EqualUnmodifiableListView) return _field0;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_field0);
}


/// Create a copy of CleanEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CleanEvent_DoneCopyWith<CleanEvent_Done> get copyWith => _$CleanEvent_DoneCopyWithImpl<CleanEvent_Done>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CleanEvent_Done&&const DeepCollectionEquality().equals(other.field0, _field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_field0));
}

@override
String toString() {
    return 'CleanEvent.done(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $CleanEvent_DoneCopyWith<$Res> implements $CleanEventCopyWith<$Res> {
  factory $CleanEvent_DoneCopyWith(CleanEvent_Done value, $Res Function(CleanEvent_Done) _then) = _$CleanEvent_DoneCopyWithImpl;
@useResult
$Res call({
 List<DevItemResult> field0
});




}
/// @nodoc
class _$CleanEvent_DoneCopyWithImpl<$Res>
    implements $CleanEvent_DoneCopyWith<$Res> {
  _$CleanEvent_DoneCopyWithImpl(this._self, this._then);

  final CleanEvent_Done _self;
  final $Res Function(CleanEvent_Done) _then;

/// Create a copy of CleanEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(CleanEvent_Done(
null == field0 ? _self._field0 : field0 // ignore: cast_nullable_to_non_nullable
as List<DevItemResult>,
  ));
}


}

/// @nodoc
mixin _$DevEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DevEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DevEvent()';
}


}

/// @nodoc
class $DevEventCopyWith<$Res>  {
$DevEventCopyWith(DevEvent _, $Res Function(DevEvent) __);
}


/// Adds pattern-matching-related methods to [DevEvent].
extension DevEventPatterns on DevEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DevEvent_Progress value)?  progress,TResult Function( DevEvent_Done value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DevEvent_Progress() when progress != null:
return progress(_that);case DevEvent_Done() when done != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DevEvent_Progress value)  progress,required TResult Function( DevEvent_Done value)  done,}){
final _that = this;
switch (_that) {
case DevEvent_Progress():
return progress(_that);case DevEvent_Done():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DevEvent_Progress value)?  progress,TResult? Function( DevEvent_Done value)?  done,}){
final _that = this;
switch (_that) {
case DevEvent_Progress() when progress != null:
return progress(_that);case DevEvent_Done() when done != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( PlatformInt64 itemsFound,  String current)?  progress,TResult Function( DevScanResult field0)?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DevEvent_Progress() when progress != null:
return progress(_that.itemsFound,_that.current);case DevEvent_Done() when done != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( PlatformInt64 itemsFound,  String current)  progress,required TResult Function( DevScanResult field0)  done,}) {final _that = this;
switch (_that) {
case DevEvent_Progress():
return progress(_that.itemsFound,_that.current);case DevEvent_Done():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( PlatformInt64 itemsFound,  String current)?  progress,TResult? Function( DevScanResult field0)?  done,}) {final _that = this;
switch (_that) {
case DevEvent_Progress() when progress != null:
return progress(_that.itemsFound,_that.current);case DevEvent_Done() when done != null:
return done(_that.field0);case _:
  return null;

}
}

}

/// @nodoc


class DevEvent_Progress extends DevEvent {
  const DevEvent_Progress({required this.itemsFound, required this.current}): super._();
  

 final  PlatformInt64 itemsFound;
 final  String current;

/// Create a copy of DevEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DevEvent_ProgressCopyWith<DevEvent_Progress> get copyWith => _$DevEvent_ProgressCopyWithImpl<DevEvent_Progress>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DevEvent_Progress&&(identical(other.itemsFound, itemsFound) || other.itemsFound == itemsFound)&&(identical(other.current, current) || other.current == current));
}


@override
int get hashCode {
    return Object.hash(runtimeType,itemsFound,current);
}

@override
String toString() {
    return 'DevEvent.progress(itemsFound: $itemsFound, current: $current)';
}


}

/// @nodoc
abstract mixin class $DevEvent_ProgressCopyWith<$Res> implements $DevEventCopyWith<$Res> {
  factory $DevEvent_ProgressCopyWith(DevEvent_Progress value, $Res Function(DevEvent_Progress) _then) = _$DevEvent_ProgressCopyWithImpl;
@useResult
$Res call({
 PlatformInt64 itemsFound, String current
});




}
/// @nodoc
class _$DevEvent_ProgressCopyWithImpl<$Res>
    implements $DevEvent_ProgressCopyWith<$Res> {
  _$DevEvent_ProgressCopyWithImpl(this._self, this._then);

  final DevEvent_Progress _self;
  final $Res Function(DevEvent_Progress) _then;

/// Create a copy of DevEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? itemsFound = null,Object? current = null,}) {
  return _then(DevEvent_Progress(
itemsFound: null == itemsFound ? _self.itemsFound : itemsFound // ignore: cast_nullable_to_non_nullable
as PlatformInt64,current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class DevEvent_Done extends DevEvent {
  const DevEvent_Done(this.field0): super._();
  

 final  DevScanResult field0;

/// Create a copy of DevEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DevEvent_DoneCopyWith<DevEvent_Done> get copyWith => _$DevEvent_DoneCopyWithImpl<DevEvent_Done>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DevEvent_Done&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'DevEvent.done(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $DevEvent_DoneCopyWith<$Res> implements $DevEventCopyWith<$Res> {
  factory $DevEvent_DoneCopyWith(DevEvent_Done value, $Res Function(DevEvent_Done) _then) = _$DevEvent_DoneCopyWithImpl;
@useResult
$Res call({
 DevScanResult field0
});




}
/// @nodoc
class _$DevEvent_DoneCopyWithImpl<$Res>
    implements $DevEvent_DoneCopyWith<$Res> {
  _$DevEvent_DoneCopyWithImpl(this._self, this._then);

  final DevEvent_Done _self;
  final $Res Function(DevEvent_Done) _then;

/// Create a copy of DevEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(DevEvent_Done(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as DevScanResult,
  ));
}


}

// dart format on
