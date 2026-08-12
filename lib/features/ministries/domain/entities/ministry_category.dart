import 'package:freezed_annotation/freezed_annotation.dart';

part 'ministry_category.freezed.dart';

@freezed
sealed class MinistryCategory with _$MinistryCategory {
  const factory MinistryCategory({required String id, required String name}) =
      _MinistryCategory;
}
