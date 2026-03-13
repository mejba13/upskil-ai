// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lesson_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$LessonEntity {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get summary => throw _privateConstructorUsedError;
  List<String> get keyConcepts => throw _privateConstructorUsedError;
  String get codeExample => throw _privateConstructorUsedError;
  String get projectTask => throw _privateConstructorUsedError;
  List<QuizQuestionEntity> get quiz => throw _privateConstructorUsedError;
  int get readTimeMin => throw _privateConstructorUsedError;
  bool get isCompleted => throw _privateConstructorUsedError;

  /// Create a copy of LessonEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $LessonEntityCopyWith<LessonEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LessonEntityCopyWith<$Res> {
  factory $LessonEntityCopyWith(
          LessonEntity value, $Res Function(LessonEntity) then) =
      _$LessonEntityCopyWithImpl<$Res, LessonEntity>;
  @useResult
  $Res call(
      {String id,
      String title,
      String summary,
      List<String> keyConcepts,
      String codeExample,
      String projectTask,
      List<QuizQuestionEntity> quiz,
      int readTimeMin,
      bool isCompleted});
}

/// @nodoc
class _$LessonEntityCopyWithImpl<$Res, $Val extends LessonEntity>
    implements $LessonEntityCopyWith<$Res> {
  _$LessonEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of LessonEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? summary = null,
    Object? keyConcepts = null,
    Object? codeExample = null,
    Object? projectTask = null,
    Object? quiz = null,
    Object? readTimeMin = null,
    Object? isCompleted = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      summary: null == summary
          ? _value.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as String,
      keyConcepts: null == keyConcepts
          ? _value.keyConcepts
          : keyConcepts // ignore: cast_nullable_to_non_nullable
              as List<String>,
      codeExample: null == codeExample
          ? _value.codeExample
          : codeExample // ignore: cast_nullable_to_non_nullable
              as String,
      projectTask: null == projectTask
          ? _value.projectTask
          : projectTask // ignore: cast_nullable_to_non_nullable
              as String,
      quiz: null == quiz
          ? _value.quiz
          : quiz // ignore: cast_nullable_to_non_nullable
              as List<QuizQuestionEntity>,
      readTimeMin: null == readTimeMin
          ? _value.readTimeMin
          : readTimeMin // ignore: cast_nullable_to_non_nullable
              as int,
      isCompleted: null == isCompleted
          ? _value.isCompleted
          : isCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$LessonEntityImplCopyWith<$Res>
    implements $LessonEntityCopyWith<$Res> {
  factory _$$LessonEntityImplCopyWith(
          _$LessonEntityImpl value, $Res Function(_$LessonEntityImpl) then) =
      __$$LessonEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String title,
      String summary,
      List<String> keyConcepts,
      String codeExample,
      String projectTask,
      List<QuizQuestionEntity> quiz,
      int readTimeMin,
      bool isCompleted});
}

/// @nodoc
class __$$LessonEntityImplCopyWithImpl<$Res>
    extends _$LessonEntityCopyWithImpl<$Res, _$LessonEntityImpl>
    implements _$$LessonEntityImplCopyWith<$Res> {
  __$$LessonEntityImplCopyWithImpl(
      _$LessonEntityImpl _value, $Res Function(_$LessonEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of LessonEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? summary = null,
    Object? keyConcepts = null,
    Object? codeExample = null,
    Object? projectTask = null,
    Object? quiz = null,
    Object? readTimeMin = null,
    Object? isCompleted = null,
  }) {
    return _then(_$LessonEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      summary: null == summary
          ? _value.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as String,
      keyConcepts: null == keyConcepts
          ? _value._keyConcepts
          : keyConcepts // ignore: cast_nullable_to_non_nullable
              as List<String>,
      codeExample: null == codeExample
          ? _value.codeExample
          : codeExample // ignore: cast_nullable_to_non_nullable
              as String,
      projectTask: null == projectTask
          ? _value.projectTask
          : projectTask // ignore: cast_nullable_to_non_nullable
              as String,
      quiz: null == quiz
          ? _value._quiz
          : quiz // ignore: cast_nullable_to_non_nullable
              as List<QuizQuestionEntity>,
      readTimeMin: null == readTimeMin
          ? _value.readTimeMin
          : readTimeMin // ignore: cast_nullable_to_non_nullable
              as int,
      isCompleted: null == isCompleted
          ? _value.isCompleted
          : isCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$LessonEntityImpl implements _LessonEntity {
  const _$LessonEntityImpl(
      {required this.id,
      required this.title,
      required this.summary,
      required final List<String> keyConcepts,
      required this.codeExample,
      required this.projectTask,
      required final List<QuizQuestionEntity> quiz,
      required this.readTimeMin,
      this.isCompleted = false})
      : _keyConcepts = keyConcepts,
        _quiz = quiz;

  @override
  final String id;
  @override
  final String title;
  @override
  final String summary;
  final List<String> _keyConcepts;
  @override
  List<String> get keyConcepts {
    if (_keyConcepts is EqualUnmodifiableListView) return _keyConcepts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_keyConcepts);
  }

  @override
  final String codeExample;
  @override
  final String projectTask;
  final List<QuizQuestionEntity> _quiz;
  @override
  List<QuizQuestionEntity> get quiz {
    if (_quiz is EqualUnmodifiableListView) return _quiz;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_quiz);
  }

  @override
  final int readTimeMin;
  @override
  @JsonKey()
  final bool isCompleted;

  @override
  String toString() {
    return 'LessonEntity(id: $id, title: $title, summary: $summary, keyConcepts: $keyConcepts, codeExample: $codeExample, projectTask: $projectTask, quiz: $quiz, readTimeMin: $readTimeMin, isCompleted: $isCompleted)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LessonEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.summary, summary) || other.summary == summary) &&
            const DeepCollectionEquality()
                .equals(other._keyConcepts, _keyConcepts) &&
            (identical(other.codeExample, codeExample) ||
                other.codeExample == codeExample) &&
            (identical(other.projectTask, projectTask) ||
                other.projectTask == projectTask) &&
            const DeepCollectionEquality().equals(other._quiz, _quiz) &&
            (identical(other.readTimeMin, readTimeMin) ||
                other.readTimeMin == readTimeMin) &&
            (identical(other.isCompleted, isCompleted) ||
                other.isCompleted == isCompleted));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      title,
      summary,
      const DeepCollectionEquality().hash(_keyConcepts),
      codeExample,
      projectTask,
      const DeepCollectionEquality().hash(_quiz),
      readTimeMin,
      isCompleted);

  /// Create a copy of LessonEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LessonEntityImplCopyWith<_$LessonEntityImpl> get copyWith =>
      __$$LessonEntityImplCopyWithImpl<_$LessonEntityImpl>(this, _$identity);
}

abstract class _LessonEntity implements LessonEntity {
  const factory _LessonEntity(
      {required final String id,
      required final String title,
      required final String summary,
      required final List<String> keyConcepts,
      required final String codeExample,
      required final String projectTask,
      required final List<QuizQuestionEntity> quiz,
      required final int readTimeMin,
      final bool isCompleted}) = _$LessonEntityImpl;

  @override
  String get id;
  @override
  String get title;
  @override
  String get summary;
  @override
  List<String> get keyConcepts;
  @override
  String get codeExample;
  @override
  String get projectTask;
  @override
  List<QuizQuestionEntity> get quiz;
  @override
  int get readTimeMin;
  @override
  bool get isCompleted;

  /// Create a copy of LessonEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LessonEntityImplCopyWith<_$LessonEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
