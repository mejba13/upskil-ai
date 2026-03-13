// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lesson_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$LessonState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(LessonEntity lesson) loaded,
    required TResult Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)
        quizActive,
    required TResult Function(LessonEntity lesson, int score) quizComplete,
    required TResult Function(String message) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(LessonEntity lesson)? loaded,
    TResult? Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)?
        quizActive,
    TResult? Function(LessonEntity lesson, int score)? quizComplete,
    TResult? Function(String message)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(LessonEntity lesson)? loaded,
    TResult Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)?
        quizActive,
    TResult Function(LessonEntity lesson, int score)? quizComplete,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_QuizActive value) quizActive,
    required TResult Function(_QuizComplete value) quizComplete,
    required TResult Function(_Error value) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_QuizActive value)? quizActive,
    TResult? Function(_QuizComplete value)? quizComplete,
    TResult? Function(_Error value)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_QuizActive value)? quizActive,
    TResult Function(_QuizComplete value)? quizComplete,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LessonStateCopyWith<$Res> {
  factory $LessonStateCopyWith(
          LessonState value, $Res Function(LessonState) then) =
      _$LessonStateCopyWithImpl<$Res, LessonState>;
}

/// @nodoc
class _$LessonStateCopyWithImpl<$Res, $Val extends LessonState>
    implements $LessonStateCopyWith<$Res> {
  _$LessonStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of LessonState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$InitialImplCopyWith<$Res> {
  factory _$$InitialImplCopyWith(
          _$InitialImpl value, $Res Function(_$InitialImpl) then) =
      __$$InitialImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$InitialImplCopyWithImpl<$Res>
    extends _$LessonStateCopyWithImpl<$Res, _$InitialImpl>
    implements _$$InitialImplCopyWith<$Res> {
  __$$InitialImplCopyWithImpl(
      _$InitialImpl _value, $Res Function(_$InitialImpl) _then)
      : super(_value, _then);

  /// Create a copy of LessonState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$InitialImpl implements _Initial {
  const _$InitialImpl();

  @override
  String toString() {
    return 'LessonState.initial()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$InitialImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(LessonEntity lesson) loaded,
    required TResult Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)
        quizActive,
    required TResult Function(LessonEntity lesson, int score) quizComplete,
    required TResult Function(String message) error,
  }) {
    return initial();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(LessonEntity lesson)? loaded,
    TResult? Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)?
        quizActive,
    TResult? Function(LessonEntity lesson, int score)? quizComplete,
    TResult? Function(String message)? error,
  }) {
    return initial?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(LessonEntity lesson)? loaded,
    TResult Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)?
        quizActive,
    TResult Function(LessonEntity lesson, int score)? quizComplete,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_QuizActive value) quizActive,
    required TResult Function(_QuizComplete value) quizComplete,
    required TResult Function(_Error value) error,
  }) {
    return initial(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_QuizActive value)? quizActive,
    TResult? Function(_QuizComplete value)? quizComplete,
    TResult? Function(_Error value)? error,
  }) {
    return initial?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_QuizActive value)? quizActive,
    TResult Function(_QuizComplete value)? quizComplete,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial(this);
    }
    return orElse();
  }
}

abstract class _Initial implements LessonState {
  const factory _Initial() = _$InitialImpl;
}

/// @nodoc
abstract class _$$LoadingImplCopyWith<$Res> {
  factory _$$LoadingImplCopyWith(
          _$LoadingImpl value, $Res Function(_$LoadingImpl) then) =
      __$$LoadingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$LoadingImplCopyWithImpl<$Res>
    extends _$LessonStateCopyWithImpl<$Res, _$LoadingImpl>
    implements _$$LoadingImplCopyWith<$Res> {
  __$$LoadingImplCopyWithImpl(
      _$LoadingImpl _value, $Res Function(_$LoadingImpl) _then)
      : super(_value, _then);

  /// Create a copy of LessonState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$LoadingImpl implements _Loading {
  const _$LoadingImpl();

  @override
  String toString() {
    return 'LessonState.loading()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$LoadingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(LessonEntity lesson) loaded,
    required TResult Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)
        quizActive,
    required TResult Function(LessonEntity lesson, int score) quizComplete,
    required TResult Function(String message) error,
  }) {
    return loading();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(LessonEntity lesson)? loaded,
    TResult? Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)?
        quizActive,
    TResult? Function(LessonEntity lesson, int score)? quizComplete,
    TResult? Function(String message)? error,
  }) {
    return loading?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(LessonEntity lesson)? loaded,
    TResult Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)?
        quizActive,
    TResult Function(LessonEntity lesson, int score)? quizComplete,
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
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_QuizActive value) quizActive,
    required TResult Function(_QuizComplete value) quizComplete,
    required TResult Function(_Error value) error,
  }) {
    return loading(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_QuizActive value)? quizActive,
    TResult? Function(_QuizComplete value)? quizComplete,
    TResult? Function(_Error value)? error,
  }) {
    return loading?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_QuizActive value)? quizActive,
    TResult Function(_QuizComplete value)? quizComplete,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(this);
    }
    return orElse();
  }
}

abstract class _Loading implements LessonState {
  const factory _Loading() = _$LoadingImpl;
}

/// @nodoc
abstract class _$$LoadedImplCopyWith<$Res> {
  factory _$$LoadedImplCopyWith(
          _$LoadedImpl value, $Res Function(_$LoadedImpl) then) =
      __$$LoadedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({LessonEntity lesson});

  $LessonEntityCopyWith<$Res> get lesson;
}

/// @nodoc
class __$$LoadedImplCopyWithImpl<$Res>
    extends _$LessonStateCopyWithImpl<$Res, _$LoadedImpl>
    implements _$$LoadedImplCopyWith<$Res> {
  __$$LoadedImplCopyWithImpl(
      _$LoadedImpl _value, $Res Function(_$LoadedImpl) _then)
      : super(_value, _then);

  /// Create a copy of LessonState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? lesson = null,
  }) {
    return _then(_$LoadedImpl(
      lesson: null == lesson
          ? _value.lesson
          : lesson // ignore: cast_nullable_to_non_nullable
              as LessonEntity,
    ));
  }

  /// Create a copy of LessonState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LessonEntityCopyWith<$Res> get lesson {
    return $LessonEntityCopyWith<$Res>(_value.lesson, (value) {
      return _then(_value.copyWith(lesson: value));
    });
  }
}

/// @nodoc

class _$LoadedImpl implements _Loaded {
  const _$LoadedImpl({required this.lesson});

  @override
  final LessonEntity lesson;

  @override
  String toString() {
    return 'LessonState.loaded(lesson: $lesson)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoadedImpl &&
            (identical(other.lesson, lesson) || other.lesson == lesson));
  }

  @override
  int get hashCode => Object.hash(runtimeType, lesson);

  /// Create a copy of LessonState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LoadedImplCopyWith<_$LoadedImpl> get copyWith =>
      __$$LoadedImplCopyWithImpl<_$LoadedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(LessonEntity lesson) loaded,
    required TResult Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)
        quizActive,
    required TResult Function(LessonEntity lesson, int score) quizComplete,
    required TResult Function(String message) error,
  }) {
    return loaded(lesson);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(LessonEntity lesson)? loaded,
    TResult? Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)?
        quizActive,
    TResult? Function(LessonEntity lesson, int score)? quizComplete,
    TResult? Function(String message)? error,
  }) {
    return loaded?.call(lesson);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(LessonEntity lesson)? loaded,
    TResult Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)?
        quizActive,
    TResult Function(LessonEntity lesson, int score)? quizComplete,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(lesson);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_QuizActive value) quizActive,
    required TResult Function(_QuizComplete value) quizComplete,
    required TResult Function(_Error value) error,
  }) {
    return loaded(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_QuizActive value)? quizActive,
    TResult? Function(_QuizComplete value)? quizComplete,
    TResult? Function(_Error value)? error,
  }) {
    return loaded?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_QuizActive value)? quizActive,
    TResult Function(_QuizComplete value)? quizComplete,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(this);
    }
    return orElse();
  }
}

abstract class _Loaded implements LessonState {
  const factory _Loaded({required final LessonEntity lesson}) = _$LoadedImpl;

  LessonEntity get lesson;

  /// Create a copy of LessonState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LoadedImplCopyWith<_$LoadedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$QuizActiveImplCopyWith<$Res> {
  factory _$$QuizActiveImplCopyWith(
          _$QuizActiveImpl value, $Res Function(_$QuizActiveImpl) then) =
      __$$QuizActiveImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {LessonEntity lesson,
      int questionIndex,
      int? selectedAnswer,
      bool showFeedback,
      List<int?> answers});

  $LessonEntityCopyWith<$Res> get lesson;
}

/// @nodoc
class __$$QuizActiveImplCopyWithImpl<$Res>
    extends _$LessonStateCopyWithImpl<$Res, _$QuizActiveImpl>
    implements _$$QuizActiveImplCopyWith<$Res> {
  __$$QuizActiveImplCopyWithImpl(
      _$QuizActiveImpl _value, $Res Function(_$QuizActiveImpl) _then)
      : super(_value, _then);

  /// Create a copy of LessonState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? lesson = null,
    Object? questionIndex = null,
    Object? selectedAnswer = freezed,
    Object? showFeedback = null,
    Object? answers = null,
  }) {
    return _then(_$QuizActiveImpl(
      lesson: null == lesson
          ? _value.lesson
          : lesson // ignore: cast_nullable_to_non_nullable
              as LessonEntity,
      questionIndex: null == questionIndex
          ? _value.questionIndex
          : questionIndex // ignore: cast_nullable_to_non_nullable
              as int,
      selectedAnswer: freezed == selectedAnswer
          ? _value.selectedAnswer
          : selectedAnswer // ignore: cast_nullable_to_non_nullable
              as int?,
      showFeedback: null == showFeedback
          ? _value.showFeedback
          : showFeedback // ignore: cast_nullable_to_non_nullable
              as bool,
      answers: null == answers
          ? _value._answers
          : answers // ignore: cast_nullable_to_non_nullable
              as List<int?>,
    ));
  }

  /// Create a copy of LessonState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LessonEntityCopyWith<$Res> get lesson {
    return $LessonEntityCopyWith<$Res>(_value.lesson, (value) {
      return _then(_value.copyWith(lesson: value));
    });
  }
}

/// @nodoc

class _$QuizActiveImpl implements _QuizActive {
  const _$QuizActiveImpl(
      {required this.lesson,
      required this.questionIndex,
      this.selectedAnswer,
      required this.showFeedback,
      required final List<int?> answers})
      : _answers = answers;

  @override
  final LessonEntity lesson;
  @override
  final int questionIndex;
  @override
  final int? selectedAnswer;
  @override
  final bool showFeedback;
  final List<int?> _answers;
  @override
  List<int?> get answers {
    if (_answers is EqualUnmodifiableListView) return _answers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_answers);
  }

  @override
  String toString() {
    return 'LessonState.quizActive(lesson: $lesson, questionIndex: $questionIndex, selectedAnswer: $selectedAnswer, showFeedback: $showFeedback, answers: $answers)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$QuizActiveImpl &&
            (identical(other.lesson, lesson) || other.lesson == lesson) &&
            (identical(other.questionIndex, questionIndex) ||
                other.questionIndex == questionIndex) &&
            (identical(other.selectedAnswer, selectedAnswer) ||
                other.selectedAnswer == selectedAnswer) &&
            (identical(other.showFeedback, showFeedback) ||
                other.showFeedback == showFeedback) &&
            const DeepCollectionEquality().equals(other._answers, _answers));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      lesson,
      questionIndex,
      selectedAnswer,
      showFeedback,
      const DeepCollectionEquality().hash(_answers));

  /// Create a copy of LessonState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$QuizActiveImplCopyWith<_$QuizActiveImpl> get copyWith =>
      __$$QuizActiveImplCopyWithImpl<_$QuizActiveImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(LessonEntity lesson) loaded,
    required TResult Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)
        quizActive,
    required TResult Function(LessonEntity lesson, int score) quizComplete,
    required TResult Function(String message) error,
  }) {
    return quizActive(
        lesson, questionIndex, selectedAnswer, showFeedback, answers);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(LessonEntity lesson)? loaded,
    TResult? Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)?
        quizActive,
    TResult? Function(LessonEntity lesson, int score)? quizComplete,
    TResult? Function(String message)? error,
  }) {
    return quizActive?.call(
        lesson, questionIndex, selectedAnswer, showFeedback, answers);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(LessonEntity lesson)? loaded,
    TResult Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)?
        quizActive,
    TResult Function(LessonEntity lesson, int score)? quizComplete,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (quizActive != null) {
      return quizActive(
          lesson, questionIndex, selectedAnswer, showFeedback, answers);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_QuizActive value) quizActive,
    required TResult Function(_QuizComplete value) quizComplete,
    required TResult Function(_Error value) error,
  }) {
    return quizActive(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_QuizActive value)? quizActive,
    TResult? Function(_QuizComplete value)? quizComplete,
    TResult? Function(_Error value)? error,
  }) {
    return quizActive?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_QuizActive value)? quizActive,
    TResult Function(_QuizComplete value)? quizComplete,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (quizActive != null) {
      return quizActive(this);
    }
    return orElse();
  }
}

abstract class _QuizActive implements LessonState {
  const factory _QuizActive(
      {required final LessonEntity lesson,
      required final int questionIndex,
      final int? selectedAnswer,
      required final bool showFeedback,
      required final List<int?> answers}) = _$QuizActiveImpl;

  LessonEntity get lesson;
  int get questionIndex;
  int? get selectedAnswer;
  bool get showFeedback;
  List<int?> get answers;

  /// Create a copy of LessonState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$QuizActiveImplCopyWith<_$QuizActiveImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$QuizCompleteImplCopyWith<$Res> {
  factory _$$QuizCompleteImplCopyWith(
          _$QuizCompleteImpl value, $Res Function(_$QuizCompleteImpl) then) =
      __$$QuizCompleteImplCopyWithImpl<$Res>;
  @useResult
  $Res call({LessonEntity lesson, int score});

  $LessonEntityCopyWith<$Res> get lesson;
}

/// @nodoc
class __$$QuizCompleteImplCopyWithImpl<$Res>
    extends _$LessonStateCopyWithImpl<$Res, _$QuizCompleteImpl>
    implements _$$QuizCompleteImplCopyWith<$Res> {
  __$$QuizCompleteImplCopyWithImpl(
      _$QuizCompleteImpl _value, $Res Function(_$QuizCompleteImpl) _then)
      : super(_value, _then);

  /// Create a copy of LessonState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? lesson = null,
    Object? score = null,
  }) {
    return _then(_$QuizCompleteImpl(
      lesson: null == lesson
          ? _value.lesson
          : lesson // ignore: cast_nullable_to_non_nullable
              as LessonEntity,
      score: null == score
          ? _value.score
          : score // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }

  /// Create a copy of LessonState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LessonEntityCopyWith<$Res> get lesson {
    return $LessonEntityCopyWith<$Res>(_value.lesson, (value) {
      return _then(_value.copyWith(lesson: value));
    });
  }
}

/// @nodoc

class _$QuizCompleteImpl implements _QuizComplete {
  const _$QuizCompleteImpl({required this.lesson, required this.score});

  @override
  final LessonEntity lesson;
  @override
  final int score;

  @override
  String toString() {
    return 'LessonState.quizComplete(lesson: $lesson, score: $score)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$QuizCompleteImpl &&
            (identical(other.lesson, lesson) || other.lesson == lesson) &&
            (identical(other.score, score) || other.score == score));
  }

  @override
  int get hashCode => Object.hash(runtimeType, lesson, score);

  /// Create a copy of LessonState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$QuizCompleteImplCopyWith<_$QuizCompleteImpl> get copyWith =>
      __$$QuizCompleteImplCopyWithImpl<_$QuizCompleteImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(LessonEntity lesson) loaded,
    required TResult Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)
        quizActive,
    required TResult Function(LessonEntity lesson, int score) quizComplete,
    required TResult Function(String message) error,
  }) {
    return quizComplete(lesson, score);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(LessonEntity lesson)? loaded,
    TResult? Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)?
        quizActive,
    TResult? Function(LessonEntity lesson, int score)? quizComplete,
    TResult? Function(String message)? error,
  }) {
    return quizComplete?.call(lesson, score);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(LessonEntity lesson)? loaded,
    TResult Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)?
        quizActive,
    TResult Function(LessonEntity lesson, int score)? quizComplete,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (quizComplete != null) {
      return quizComplete(lesson, score);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_QuizActive value) quizActive,
    required TResult Function(_QuizComplete value) quizComplete,
    required TResult Function(_Error value) error,
  }) {
    return quizComplete(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_QuizActive value)? quizActive,
    TResult? Function(_QuizComplete value)? quizComplete,
    TResult? Function(_Error value)? error,
  }) {
    return quizComplete?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_QuizActive value)? quizActive,
    TResult Function(_QuizComplete value)? quizComplete,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (quizComplete != null) {
      return quizComplete(this);
    }
    return orElse();
  }
}

abstract class _QuizComplete implements LessonState {
  const factory _QuizComplete(
      {required final LessonEntity lesson,
      required final int score}) = _$QuizCompleteImpl;

  LessonEntity get lesson;
  int get score;

  /// Create a copy of LessonState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$QuizCompleteImplCopyWith<_$QuizCompleteImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ErrorImplCopyWith<$Res> {
  factory _$$ErrorImplCopyWith(
          _$ErrorImpl value, $Res Function(_$ErrorImpl) then) =
      __$$ErrorImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String message});
}

/// @nodoc
class __$$ErrorImplCopyWithImpl<$Res>
    extends _$LessonStateCopyWithImpl<$Res, _$ErrorImpl>
    implements _$$ErrorImplCopyWith<$Res> {
  __$$ErrorImplCopyWithImpl(
      _$ErrorImpl _value, $Res Function(_$ErrorImpl) _then)
      : super(_value, _then);

  /// Create a copy of LessonState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
  }) {
    return _then(_$ErrorImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$ErrorImpl implements _Error {
  const _$ErrorImpl({required this.message});

  @override
  final String message;

  @override
  String toString() {
    return 'LessonState.error(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ErrorImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of LessonState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ErrorImplCopyWith<_$ErrorImpl> get copyWith =>
      __$$ErrorImplCopyWithImpl<_$ErrorImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(LessonEntity lesson) loaded,
    required TResult Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)
        quizActive,
    required TResult Function(LessonEntity lesson, int score) quizComplete,
    required TResult Function(String message) error,
  }) {
    return error(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(LessonEntity lesson)? loaded,
    TResult? Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)?
        quizActive,
    TResult? Function(LessonEntity lesson, int score)? quizComplete,
    TResult? Function(String message)? error,
  }) {
    return error?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(LessonEntity lesson)? loaded,
    TResult Function(LessonEntity lesson, int questionIndex,
            int? selectedAnswer, bool showFeedback, List<int?> answers)?
        quizActive,
    TResult Function(LessonEntity lesson, int score)? quizComplete,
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
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_QuizActive value) quizActive,
    required TResult Function(_QuizComplete value) quizComplete,
    required TResult Function(_Error value) error,
  }) {
    return error(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_QuizActive value)? quizActive,
    TResult? Function(_QuizComplete value)? quizComplete,
    TResult? Function(_Error value)? error,
  }) {
    return error?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_QuizActive value)? quizActive,
    TResult Function(_QuizComplete value)? quizComplete,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(this);
    }
    return orElse();
  }
}

abstract class _Error implements LessonState {
  const factory _Error({required final String message}) = _$ErrorImpl;

  String get message;

  /// Create a copy of LessonState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ErrorImplCopyWith<_$ErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
