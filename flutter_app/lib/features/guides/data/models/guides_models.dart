import 'package:freezed_annotation/freezed_annotation.dart';

part 'guides_models.freezed.dart';
part 'guides_models.g.dart';

@freezed
abstract class GuideCategoryDto with _$GuideCategoryDto {
  const factory GuideCategoryDto({
    required String slug,
    required String name,
    @JsonKey(name: 'guide_count') required int guideCount,
  }) = _GuideCategoryDto;

  factory GuideCategoryDto.fromJson(Map<String, dynamic> json) =>
      _$GuideCategoryDtoFromJson(json);
}

@freezed
abstract class GuideBookmarkDto with _$GuideBookmarkDto {
  const factory GuideBookmarkDto({
    required String id,
    @JsonKey(name: 'guide_slug') required String guideSlug,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _GuideBookmarkDto;

  factory GuideBookmarkDto.fromJson(Map<String, dynamic> json) =>
      _$GuideBookmarkDtoFromJson(json);
}

@freezed
abstract class GuideProgressDto with _$GuideProgressDto {
  const factory GuideProgressDto({
    @JsonKey(name: 'guide_slug') required String guideSlug,
    @JsonKey(name: 'completed_steps') required List<int> completedSteps,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _GuideProgressDto;

  factory GuideProgressDto.fromJson(Map<String, dynamic> json) =>
      _$GuideProgressDtoFromJson(json);
}

@freezed
abstract class GuideProgressUpdateRequestDto
    with _$GuideProgressUpdateRequestDto {
  const factory GuideProgressUpdateRequestDto({
    @JsonKey(name: 'completed_steps') required List<int> completedSteps,
  }) = _GuideProgressUpdateRequestDto;

  factory GuideProgressUpdateRequestDto.fromJson(Map<String, dynamic> json) =>
      _$GuideProgressUpdateRequestDtoFromJson(json);
}
