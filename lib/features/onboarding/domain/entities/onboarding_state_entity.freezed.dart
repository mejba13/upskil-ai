// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_state_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$OnboardingStateEntity {
  int get currentStep => throw _privateConstructorUsedError;
  String? get selectedCareerTrack => throw _privateConstructorUsedError;
  List<String> get selectedSkills => throw _privateConstructorUsedError;
  String? get experienceLevel => throw _privateConstructorUsedError;
  String? get learningGoal => throw _privateConstructorUsedError;

  /// Create a copy of OnboardingStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OnboardingStateEntityCopyWith<OnboardingStateEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OnboardingStateEntityCopyWith<$Res> {
  factory $OnboardingStateEntityCopyWith(OnboardingStateEntity value,
          $Res Function(OnboardingStateEntity) then) =
      _$OnboardingStateEntityCopyWithImpl<$Res, OnboardingStateEntity>;
  @useResult
  $Res call(
      {int currentStep,
      String? selectedCareerTrack,
      List<String> selectedSkills,
      String? experienceLevel,
      String? learningGoal});
}

/// @nodoc
class _$OnboardingStateEntityCopyWithImpl<$Res,
        $Val extends OnboardingStateEntity>
    implements $OnboardingStateEntityCopyWith<$Res> {
  _$OnboardingStateEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OnboardingStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? currentStep = null,
    Object? selectedCareerTrack = freezed,
    Object? selectedSkills = null,
    Object? experienceLevel = freezed,
    Object? learningGoal = freezed,
  }) {
    return _then(_value.copyWith(
      currentStep: null == currentStep
          ? _value.currentStep
          : currentStep // ignore: cast_nullable_to_non_nullable
              as int,
      selectedCareerTrack: freezed == selectedCareerTrack
          ? _value.selectedCareerTrack
          : selectedCareerTrack // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedSkills: null == selectedSkills
          ? _value.selectedSkills
          : selectedSkills // ignore: cast_nullable_to_non_nullable
              as List<String>,
      experienceLevel: freezed == experienceLevel
          ? _value.experienceLevel
          : experienceLevel // ignore: cast_nullable_to_non_nullable
              as String?,
      learningGoal: freezed == learningGoal
          ? _value.learningGoal
          : learningGoal // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$OnboardingStateEntityImplCopyWith<$Res>
    implements $OnboardingStateEntityCopyWith<$Res> {
  factory _$$OnboardingStateEntityImplCopyWith(
          _$OnboardingStateEntityImpl value,
          $Res Function(_$OnboardingStateEntityImpl) then) =
      __$$OnboardingStateEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int currentStep,
      String? selectedCareerTrack,
      List<String> selectedSkills,
      String? experienceLevel,
      String? learningGoal});
}

/// @nodoc
class __$$OnboardingStateEntityImplCopyWithImpl<$Res>
    extends _$OnboardingStateEntityCopyWithImpl<$Res,
        _$OnboardingStateEntityImpl>
    implements _$$OnboardingStateEntityImplCopyWith<$Res> {
  __$$OnboardingStateEntityImplCopyWithImpl(_$OnboardingStateEntityImpl _value,
      $Res Function(_$OnboardingStateEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of OnboardingStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? currentStep = null,
    Object? selectedCareerTrack = freezed,
    Object? selectedSkills = null,
    Object? experienceLevel = freezed,
    Object? learningGoal = freezed,
  }) {
    return _then(_$OnboardingStateEntityImpl(
      currentStep: null == currentStep
          ? _value.currentStep
          : currentStep // ignore: cast_nullable_to_non_nullable
              as int,
      selectedCareerTrack: freezed == selectedCareerTrack
          ? _value.selectedCareerTrack
          : selectedCareerTrack // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedSkills: null == selectedSkills
          ? _value._selectedSkills
          : selectedSkills // ignore: cast_nullable_to_non_nullable
              as List<String>,
      experienceLevel: freezed == experienceLevel
          ? _value.experienceLevel
          : experienceLevel // ignore: cast_nullable_to_non_nullable
              as String?,
      learningGoal: freezed == learningGoal
          ? _value.learningGoal
          : learningGoal // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$OnboardingStateEntityImpl extends _OnboardingStateEntity {
  const _$OnboardingStateEntityImpl(
      {required this.currentStep,
      this.selectedCareerTrack,
      final List<String> selectedSkills = const [],
      this.experienceLevel,
      this.learningGoal})
      : _selectedSkills = selectedSkills,
        super._();

  @override
  final int currentStep;
  @override
  final String? selectedCareerTrack;
  final List<String> _selectedSkills;
  @override
  @JsonKey()
  List<String> get selectedSkills {
    if (_selectedSkills is EqualUnmodifiableListView) return _selectedSkills;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_selectedSkills);
  }

  @override
  final String? experienceLevel;
  @override
  final String? learningGoal;

  @override
  String toString() {
    return 'OnboardingStateEntity(currentStep: $currentStep, selectedCareerTrack: $selectedCareerTrack, selectedSkills: $selectedSkills, experienceLevel: $experienceLevel, learningGoal: $learningGoal)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OnboardingStateEntityImpl &&
            (identical(other.currentStep, currentStep) ||
                other.currentStep == currentStep) &&
            (identical(other.selectedCareerTrack, selectedCareerTrack) ||
                other.selectedCareerTrack == selectedCareerTrack) &&
            const DeepCollectionEquality()
                .equals(other._selectedSkills, _selectedSkills) &&
            (identical(other.experienceLevel, experienceLevel) ||
                other.experienceLevel == experienceLevel) &&
            (identical(other.learningGoal, learningGoal) ||
                other.learningGoal == learningGoal));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      currentStep,
      selectedCareerTrack,
      const DeepCollectionEquality().hash(_selectedSkills),
      experienceLevel,
      learningGoal);

  /// Create a copy of OnboardingStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OnboardingStateEntityImplCopyWith<_$OnboardingStateEntityImpl>
      get copyWith => __$$OnboardingStateEntityImplCopyWithImpl<
          _$OnboardingStateEntityImpl>(this, _$identity);
}

abstract class _OnboardingStateEntity extends OnboardingStateEntity {
  const factory _OnboardingStateEntity(
      {required final int currentStep,
      final String? selectedCareerTrack,
      final List<String> selectedSkills,
      final String? experienceLevel,
      final String? learningGoal}) = _$OnboardingStateEntityImpl;
  const _OnboardingStateEntity._() : super._();

  @override
  int get currentStep;
  @override
  String? get selectedCareerTrack;
  @override
  List<String> get selectedSkills;
  @override
  String? get experienceLevel;
  @override
  String? get learningGoal;

  /// Create a copy of OnboardingStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OnboardingStateEntityImplCopyWith<_$OnboardingStateEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
