import 'package:freezed_annotation/freezed_annotation.dart';

part 'fund.freezed.dart';

@freezed
sealed class Fund with _$Fund {
  const factory Fund({
    required String id,
    required String name,
    String? description,
    String? imageUrl,
    @Default(true) bool isActive,
    @Default(0) int sortOrder,
    /// Set only when this fund is running as a goal-tracked campaign —
    /// a plain giving category otherwise. See migration `00034`.
    int? goalAmountCents,
    DateTime? campaignEndsAt,
  }) = _Fund;
}

extension FundX on Fund {
  bool get isCampaign => goalAmountCents != null;
}
