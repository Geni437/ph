import 'package:freezed_annotation/freezed_annotation.dart';

part 'church_settings.freezed.dart';

/// `church_settings` is a singleton row — same shape `LiveStreamStatus`
/// established — describing the church itself for the admin Settings
/// screen. See migration `00030_create_church_settings.sql`.
@freezed
sealed class ChurchSettings with _$ChurchSettings {
  const factory ChurchSettings({
    required String id,
    required String churchName,
    String? address,
    String? phone,
    String? email,
    String? websiteUrl,
    String? facebookUrl,
    String? instagramUrl,
    String? youtubeUrl,
    String? aboutText,
    String? logoUrl,
  }) = _ChurchSettings;
}
