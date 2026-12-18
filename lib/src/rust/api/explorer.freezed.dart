// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'explorer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExplorerEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ExplorerEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ExplorerEvent()';
}


}

/// @nodoc
class $ExplorerEventCopyWith<$Res>  {
$ExplorerEventCopyWith(ExplorerEvent _, $Res Function(ExplorerEvent) __);
}


/// Adds pattern-matching-related methods to [ExplorerEvent].
extension ExplorerEventPatterns on ExplorerEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ExplorerEvent_Entry value)?  entry,TResult Function( ExplorerEvent_Done value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ExplorerEvent_Entry() when entry != null:
return entry(_that);case ExplorerEvent_Done() when done != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ExplorerEvent_Entry value)  entry,required TResult Function( ExplorerEvent_Done value)  done,}){
final _that = this;
switch (_that) {
case ExplorerEvent_Entry():
return entry(_that);case ExplorerEvent_Done():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ExplorerEvent_Entry value)?  entry,TResult? Function( ExplorerEvent_Done value)?  done,}){
final _that = this;
switch (_that) {
case ExplorerEvent_Entry() when entry != null:
return entry(_that);case ExplorerEvent_Done() when done != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( ExplorerEntry field0)?  entry,TResult Function( bool unreadable)?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ExplorerEvent_Entry() when entry != null:
return entry(_that.field0);case ExplorerEvent_Done() when done != null:
return done(_that.unreadable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( ExplorerEntry field0)  entry,required TResult Function( bool unreadable)  done,}) {final _that = this;
switch (_that) {
case ExplorerEvent_Entry():
return entry(_that.field0);case ExplorerEvent_Done():
return done(_that.unreadable);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( ExplorerEntry field0)?  entry,TResult? Function( bool unreadable)?  done,}) {final _that = this;
switch (_that) {
case ExplorerEvent_Entry() when entry != null:
return entry(_that.field0);case ExplorerEvent_Done() when done != null:
return done(_that.unreadable);case _:
  return null;

}
}

}

/// @nodoc


class ExplorerEvent_Entry extends ExplorerEvent {
  const ExplorerEvent_Entry(this.field0): super._();
  

 final  ExplorerEntry field0;

/// Create a copy of ExplorerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExplorerEvent_EntryCopyWith<ExplorerEvent_Entry> get copyWith => _$ExplorerEvent_EntryCopyWithImpl<ExplorerEvent_Entry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ExplorerEvent_Entry&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'ExplorerEvent.entry(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $ExplorerEvent_EntryCopyWith<$Res> implements $ExplorerEventCopyWith<$Res> {
  factory $ExplorerEvent_EntryCopyWith(ExplorerEvent_Entry value, $Res Function(ExplorerEvent_Entry) _then) = _$ExplorerEvent_EntryCopyWithImpl;
@useResult
$Res call({
 ExplorerEntry field0
});




}
/// @nodoc
class _$ExplorerEvent_EntryCopyWithImpl<$Res>
    implements $ExplorerEvent_EntryCopyWith<$Res> {
  _$ExplorerEvent_EntryCopyWithImpl(this._self, this._then);

  final ExplorerEvent_Entry _self;
  final $Res Function(ExplorerEvent_Entry) _then;

/// Create a copy of ExplorerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(ExplorerEvent_Entry(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as ExplorerEntry,
  ));
}


}

/// @nodoc


class ExplorerEvent_Done extends ExplorerEvent {
  const ExplorerEvent_Done({required this.unreadable}): super._();
  

 final  bool unreadable;

/// Create a copy of ExplorerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExplorerEvent_DoneCopyWith<ExplorerEvent_Done> get copyWith => _$ExplorerEvent_DoneCopyWithImpl<ExplorerEvent_Done>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ExplorerEvent_Done&&(identical(other.unreadable, unreadable) || other.unreadable == unreadable));
}


@override
int get hashCode {
    return Object.hash(runtimeType,unreadable);
}

@override
String toString() {
    return 'ExplorerEvent.done(unreadable: $unreadable)';
}


}

/// @nodoc
abstract mixin class $ExplorerEvent_DoneCopyWith<$Res> implements $ExplorerEventCopyWith<$Res> {
  factory $ExplorerEvent_DoneCopyWith(ExplorerEvent_Done value, $Res Function(ExplorerEvent_Done) _then) = _$ExplorerEvent_DoneCopyWithImpl;
@useResult
$Res call({
 bool unreadable
});




}
/// @nodoc
class _$ExplorerEvent_DoneCopyWithImpl<$Res>
    implements $ExplorerEvent_DoneCopyWith<$Res> {
  _$ExplorerEvent_DoneCopyWithImpl(this._self, this._then);

  final ExplorerEvent_Done _self;
  final $Res Function(ExplorerEvent_Done) _then;

/// Create a copy of ExplorerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? unreadable = null,}) {
  return _then(ExplorerEvent_Done(
unreadable: null == unreadable ? _self.unreadable : unreadable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
