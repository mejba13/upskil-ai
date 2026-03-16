// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'learn_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$LearnState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() loading,
    required TResult Function(String selectedTrack, List<String> skills,
            Set<String> completedLessonIds, String experienceLevel)
        loaded,
    required TResult Function(String message) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? loading,
    TResult? Function(String selectedTrack, List<String> skills,
            Set<String> completedLessonIds, String experienceLevel)?
        loaded,
    TResult? Function(String message)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? loading,
    TResult Function(String selectedTrack, List<String> skills,
            Set<String> completedLessonIds, String experienceLevel)?
        loaded,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(LearnStateLoading value) loading,
    required TResult Function(LearnStateLoaded value) loaded,
    required TResult Function(LearnStateError value) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(LearnStateLoading value)? loading,
    TResult? Function(LearnStateLoaded value)? loaded,
    TResult? Function(LearnStateError value)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(LearnStateLoading value)? loading,
    TResult Function(LearnStateLoaded value)? loaded,
    TResult Function(LearnStateError value)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LearnStateCopyWith<$Res> {
  factory $LearnStateCopyWith(
          LearnState value, $Res Function(LearnState) then) =
      _$LearnStateCopyWithImpl<$Res, LearnState>;
}

/// @nodoc
class _$LearnStateCopyWithImpl<$Res, $Val extends LearnState>
    implements $LearnStateCopyWith<$Res> {
  _$LearnStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of LearnState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$LearnStateLoadingImplCopyWith<$Res> {
  factory _$$LearnStateLoadingImplCopyWith(_$LearnStateLoadingImpl value,
          $Res Function(_$LearnStateLoadingImpl) then) =
      __$$LearnStateLoadingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$LearnStateLoadingImplCopyWithImpl<$Res>
    extends _$LearnStateCopyWithImpl<$Res, _$LearnStateLoadingImpl>
    implements _$$LearnStateLoadingImplCopyWith<$Res> {
  __$$LearnStateLoadingImplCopyWithImpl(_$LearnStateLoadingImpl _value,
      $Res Function(_$LearnStateLoadingImpl) _then)
      : super(_value, _then);

  /// Create a copy of LearnState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$LearnStateLoadingImpl implements LearnStateLoading {
  const _$LearnStateLoadingImpl();

  @override
  String toString() {
    return 'LearnState.loading()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$LearnStateLoadingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() loading,
    required TResult Function(String selectedTrack, List<String> skills,
            Set<String> completedLessonIds, String experienceLevel)
        loaded,
    required TResult Function(String message) error,
  }) {
    return loading();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? loading,
    TResult? Function(String selectedTrack, List<String> skills,
            Set<String> completedLessonIds, String experienceLevel)?
        loaded,
    TResult? Function(String message)? error,
  }) {
    return loading?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? loading,
    TResult Function(String selectedTrack, List<String> skills,
            Set<String> completedLessonIds, String experienceLevel)?
        loaded,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(LearnStateLoading value) loading,
    required TResult Function(LearnStateLoaded value) loaded,
    required TResult Function(LearnStateError value) error,
  }) {
    return loading(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(LearnStateLoading value)? loading,
    TResult? Function(LearnStateLoaded value)? loaded,
    TResult? Function(LearnStateError value)? error,
  }) {
    return loading?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(LearnStateLoading value)? loading,
    TResult Function(LearnStateLoaded value)? loaded,
    TResult Function(LearnStateError value)? error,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(this);
    }
    return orElse();
  }
}

abstract class LearnStateLoading implements LearnState {
  const factory LearnStateLoading() = _$LearnStateLoadingImpl;
}

/// @nodoc
abstract class _$$LearnStateLoadedImplCopyWith<$Res> {
  factory _$$LearnStateLoadedImplCopyWith(_$LearnStateLoadedImpl value,
          $Res Function(_$LearnStateLoadedImpl) then) =
      __$$LearnStateLoadedImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {String selectedTrack,
      List<String> skills,
      Set<String> completedLessonIds,
      String experienceLevel});
}

/// @nodoc
class __$$LearnStateLoadedImplCopyWithImpl<$Res>
    extends _$LearnStateCopyWithImpl<$Res, _$LearnStateLoadedImpl>
    implements _$$LearnStateLoadedImplCopyWith<$Res> {
  __$$LearnStateLoadedImplCopyWithImpl(_$LearnStateLoadedImpl _value,
      $Res Function(_$LearnStateLoadedImpl) _then)
      : super(_value, _then);

  /// Create a copy of LearnState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? selectedTrack = null,
    Object? skills = null,
    Object? completedLessonIds = null,
    Object? experienceLevel = null,
  }) {
    return _then(_$LearnStateLoadedImpl(
      selectedTrack: null == selectedTrack
          ? _value.selectedTrack
          : selectedTrack // ignore: cast_nullable_to_non_nullable
              as String,
      skills: null == skills
          ? _value._skills
          : skills // ignore: cast_nullable_to_non_nullable
              as List<String>,
      completedLessonIds: null == completedLessonIds
          ? _value._completedLessonIds
          : completedLessonIds // ignore: cast_nullable_to_non_nullable
              as Set<String>,
      experienceLevel: null == experienceLevel
          ? _value.experienceLevel
          : experienceLevel // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$LearnStateLoadedImpl implements LearnStateLoaded {
  const _$LearnStateLoadedImpl(
      {required this.selectedTrack,
      required final List<String> skills,
      required final Set<String> completedLessonIds,
      required this.experienceLevel})
      : _skills = skills,
        _completedLessonIds = completedLessonIds;

  @override
  final String selectedTrack;
  final List<String> _skills;
  @override
  List<String> get skills {
    if (_skills is EqualUnmodifiableListView) return _skills;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_skills);
  }

  final Set<String> _completedLessonIds;
  @override
  Set<String> get completedLessonIds {
    if (_completedLessonIds is EqualUnmodifiableSetView)
      return _completedLessonIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableSetView(_completedLessonIds);
  }

  @override
  final String experienceLevel;

  @override
  String toString() {
    return 'LearnState.loaded(selectedTrack: $selectedTrack, skills: $skills, completedLessonIds: $completedLessonIds, experienceLevel: $experienceLevel)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LearnStateLoadedImpl &&
            (identical(other.selectedTrack, selectedTrack) ||
                other.selectedTrack == selectedTrack) &&
            const DeepCollectionEquality().equals(other._skills, _skills) &&
            const DeepCollectionEquality()
                .equals(other._completedLessonIds, _completedLessonIds) &&
            (identical(other.experienceLevel, experienceLevel) ||
                other.experienceLevel == experienceLevel));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      selectedTrack,
      const DeepCollectionEquality().hash(_skills),
      const DeepCollectionEquality().hash(_completedLessonIds),
      experienceLevel);

  /// Create a copy of LearnState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LearnStateLoadedImplCopyWith<_$LearnStateLoadedImpl> get copyWith =>
      __$$LearnStateLoadedImplCopyWithImpl<_$LearnStateLoadedImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() loading,
    required TResult Function(String selectedTrack, List<String> skills,
            Set<String> completedLessonIds, String experienceLevel)
        loaded,
    required TResult Function(String message) error,
  }) {
    return loaded(selectedTrack, skills, completedLessonIds, experienceLevel);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? loading,
    TResult? Function(String selectedTrack, List<String> skills,
            Set<String> completedLessonIds, String experienceLevel)?
        loaded,
    TResult? Function(String message)? error,
  }) {
    return loaded?.call(
        selectedTrack, skills, completedLessonIds, experienceLevel);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? loading,
    TResult Function(String selectedTrack, List<String> skills,
            Set<String> completedLessonIds, String experienceLevel)?
        loaded,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(selectedTrack, skills, completedLessonIds, experienceLevel);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(LearnStateLoading value) loading,
    required TResult Function(LearnStateLoaded value) loaded,
    required TResult Function(LearnStateError value) error,
  }) {
    return loaded(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(LearnStateLoading value)? loading,
    TResult? Function(LearnStateLoaded value)? loaded,
    TResult? Function(LearnStateError value)? error,
  }) {
    return loaded?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(LearnStateLoading value)? loading,
    TResult Function(LearnStateLoaded value)? loaded,
    TResult Function(LearnStateError value)? error,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(this);
    }
    return orElse();
  }
}

abstract class LearnStateLoaded implements LearnState {
  const factory LearnStateLoaded(
      {required final String selectedTrack,
      required final List<String> skills,
      required final Set<String> completedLessonIds,
      required final String experienceLevel}) = _$LearnStateLoadedImpl;

  String get selectedTrack;
  List<String> get skills;
  Set<String> get completedLessonIds;
  String get experienceLevel;

  /// Create a copy of LearnState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LearnStateLoadedImplCopyWith<_$LearnStateLoadedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$LearnStateErrorImplCopyWith<$Res> {
  factory _$$LearnStateErrorImplCopyWith(_$LearnStateErrorImpl value,
          $Res Function(_$LearnStateErrorImpl) then) =
      __$$LearnStateErrorImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String message});
}

/// @nodoc
class __$$LearnStateErrorImplCopyWithImpl<$Res>
    extends _$LearnStateCopyWithImpl<$Res, _$LearnStateErrorImpl>
    implements _$$LearnStateErrorImplCopyWith<$Res> {
  __$$LearnStateErrorImplCopyWithImpl(
      _$LearnStateErrorImpl _value, $Res Function(_$LearnStateErrorImpl) _then)
      : super(_value, _then);

  /// Create a copy of LearnState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
  }) {
    return _then(_$LearnStateErrorImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$LearnStateErrorImpl implements LearnStateError {
  const _$LearnStateErrorImpl({required this.message});

  @override
  final String message;

  @override
  String toString() {
    return 'LearnState.error(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LearnStateErrorImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of LearnState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LearnStateErrorImplCopyWith<_$LearnStateErrorImpl> get copyWith =>
      __$$LearnStateErrorImplCopyWithImpl<_$LearnStateErrorImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() loading,
    required TResult Function(String selectedTrack, List<String> skills,
            Set<String> completedLessonIds, String experienceLevel)
        loaded,
    required TResult Function(String message) error,
  }) {
    return error(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? loading,
    TResult? Function(String selectedTrack, List<String> skills,
            Set<String> completedLessonIds, String experienceLevel)?
        loaded,
    TResult? Function(String message)? error,
  }) {
    return error?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? loading,
    TResult Function(String selectedTrack, List<String> skills,
            Set<String> completedLessonIds, String experienceLevel)?
        loaded,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(LearnStateLoading value) loading,
    required TResult Function(LearnStateLoaded value) loaded,
    required TResult Function(LearnStateError value) error,
  }) {
    return error(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(LearnStateLoading value)? loading,
    TResult? Function(LearnStateLoaded value)? loaded,
    TResult? Function(LearnStateError value)? error,
  }) {
    return error?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(LearnStateLoading value)? loading,
    TResult Function(LearnStateLoaded value)? loaded,
    TResult Function(LearnStateError value)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(this);
    }
    return orElse();
  }
}

abstract class LearnStateError implements LearnState {
  const factory LearnStateError({required final String message}) =
      _$LearnStateErrorImpl;

  String get message;

  /// Create a copy of LearnState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LearnStateErrorImplCopyWith<_$LearnStateErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
