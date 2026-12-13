// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'connectivity_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConnectivityState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectivityState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ConnectivityState()';
}


}

/// @nodoc
class $ConnectivityStateCopyWith<$Res>  {
$ConnectivityStateCopyWith(ConnectivityState _, $Res Function(ConnectivityState) __);
}


/// Adds pattern-matching-related methods to [ConnectivityState].
extension ConnectivityStatePatterns on ConnectivityState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( HiddenConnectivityState value)?  hidden,TResult Function( OfflineConnectivityState value)?  offline,TResult Function( RestoredConnectivityState value)?  restored,required TResult orElse(),}){
final _that = this;
switch (_that) {
case HiddenConnectivityState() when hidden != null:
return hidden(_that);case OfflineConnectivityState() when offline != null:
return offline(_that);case RestoredConnectivityState() when restored != null:
return restored(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( HiddenConnectivityState value)  hidden,required TResult Function( OfflineConnectivityState value)  offline,required TResult Function( RestoredConnectivityState value)  restored,}){
final _that = this;
switch (_that) {
case HiddenConnectivityState():
return hidden(_that);case OfflineConnectivityState():
return offline(_that);case RestoredConnectivityState():
return restored(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( HiddenConnectivityState value)?  hidden,TResult? Function( OfflineConnectivityState value)?  offline,TResult? Function( RestoredConnectivityState value)?  restored,}){
final _that = this;
switch (_that) {
case HiddenConnectivityState() when hidden != null:
return hidden(_that);case OfflineConnectivityState() when offline != null:
return offline(_that);case RestoredConnectivityState() when restored != null:
return restored(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  hidden,TResult Function()?  offline,TResult Function()?  restored,required TResult orElse(),}) {final _that = this;
switch (_that) {
case HiddenConnectivityState() when hidden != null:
return hidden();case OfflineConnectivityState() when offline != null:
return offline();case RestoredConnectivityState() when restored != null:
return restored();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  hidden,required TResult Function()  offline,required TResult Function()  restored,}) {final _that = this;
switch (_that) {
case HiddenConnectivityState():
return hidden();case OfflineConnectivityState():
return offline();case RestoredConnectivityState():
return restored();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  hidden,TResult? Function()?  offline,TResult? Function()?  restored,}) {final _that = this;
switch (_that) {
case HiddenConnectivityState() when hidden != null:
return hidden();case OfflineConnectivityState() when offline != null:
return offline();case RestoredConnectivityState() when restored != null:
return restored();case _:
  return null;

}
}

}

/// @nodoc


class HiddenConnectivityState extends ConnectivityState {
  const HiddenConnectivityState(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HiddenConnectivityState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ConnectivityState.hidden()';
}


}

/// @nodoc
class $HiddenConnectivityStateCopyWith<$Res> implements $ConnectivityStateCopyWith<$Res> {
$HiddenConnectivityStateCopyWith(HiddenConnectivityState _, $Res Function(HiddenConnectivityState) __);
}
/// @nodoc
class _$HiddenConnectivityStateCopyWithImpl<$Res>
    implements $HiddenConnectivityStateCopyWith<$Res> {
  _$HiddenConnectivityStateCopyWithImpl(this._self, this._then);

  final HiddenConnectivityState _self;
  final $Res Function(HiddenConnectivityState) _then;




}

/// @nodoc


class OfflineConnectivityState extends ConnectivityState {
  const OfflineConnectivityState(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OfflineConnectivityState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ConnectivityState.offline()';
}


}

/// @nodoc
class $OfflineConnectivityStateCopyWith<$Res> implements $ConnectivityStateCopyWith<$Res> {
$OfflineConnectivityStateCopyWith(OfflineConnectivityState _, $Res Function(OfflineConnectivityState) __);
}
/// @nodoc
class _$OfflineConnectivityStateCopyWithImpl<$Res>
    implements $OfflineConnectivityStateCopyWith<$Res> {
  _$OfflineConnectivityStateCopyWithImpl(this._self, this._then);

  final OfflineConnectivityState _self;
  final $Res Function(OfflineConnectivityState) _then;




}

/// @nodoc


class RestoredConnectivityState extends ConnectivityState {
  const RestoredConnectivityState(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RestoredConnectivityState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ConnectivityState.restored()';
}


}

/// @nodoc
class $RestoredConnectivityStateCopyWith<$Res> implements $ConnectivityStateCopyWith<$Res> {
$RestoredConnectivityStateCopyWith(RestoredConnectivityState _, $Res Function(RestoredConnectivityState) __);
}
/// @nodoc
class _$RestoredConnectivityStateCopyWithImpl<$Res>
    implements $RestoredConnectivityStateCopyWith<$Res> {
  _$RestoredConnectivityStateCopyWithImpl(this._self, this._then);

  final RestoredConnectivityState _self;
  final $Res Function(RestoredConnectivityState) _then;




}

// dart format on
