import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/ministries/domain/entities/ministry.dart';
import 'package:kingdom_platform/features/ministries/domain/entities/ministry_category.dart';
import 'package:kingdom_platform/features/ministries/domain/entities/ministry_member.dart';
import 'package:kingdom_platform/features/ministries/domain/entities/ministry_membership.dart';
import 'package:kingdom_platform/features/ministries/domain/repositories/ministries_repository.dart';

const MinistryCategory testMinistryCategory = MinistryCategory(
  id: 'c1',
  name: 'Worship',
);

final Ministry testMinistry = Ministry(
  id: 'm1',
  name: 'Worship Team',
  location: 'Main Sanctuary',
  categoryId: testMinistryCategory.id,
  categoryName: testMinistryCategory.name,
  leaderId: 'leader-1',
  leaderName: 'Pastor John',
);

const Ministry testMinistry2 = Ministry(
  id: 'm2',
  name: 'Community Outreach',
  location: 'Fellowship Hall',
);

const MinistryMember testPendingMember = MinistryMember(
  userId: 'u2',
  displayName: 'New Requester',
  status: MembershipStatus.pending,
);

const MinistryMember testApprovedMember = MinistryMember(
  userId: 'u3',
  displayName: 'Existing Member',
  status: MembershipStatus.approved,
);

/// Hand-written test double — same pattern as `FakeEventsRepository`.
class FakeMinistriesRepository implements MinistriesRepository {
  FakeMinistriesRepository({this.failureToReturn});

  Failure? failureToReturn;
  final Map<String, MinistryMembership> memberships = {};
  List<MinistryMember> membersToReturn = [testPendingMember, testApprovedMember];
  int decideMembershipCallCount = 0;
  int removeMemberCallCount = 0;
  int getMinistryMembersCallCount = 0;
  ({String? id, Map<String, dynamic> data})? lastSaveArgs;
  String? lastDeletedMinistryId;

  @override
  Future<Result<List<Ministry>>> getMinistries() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success([testMinistry, testMinistry2]);
  }

  @override
  Future<Result<Ministry>> getMinistry(String ministryId) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(testMinistry);
  }

  @override
  Future<Result<List<MinistryCategory>>> getMinistryCategories() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success([testMinistryCategory]);
  }

  @override
  Future<Result<MinistryMembership?>> getMyMembership({
    required String userId,
    required String ministryId,
  }) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(memberships[ministryId]);
  }

  @override
  Future<Result<List<Ministry>>> getMyMinistries(String userId) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    final approvedIds = memberships.entries
        .where((entry) => entry.value.status == MembershipStatus.approved)
        .map((entry) => entry.key)
        .toSet();
    return Result.success(
      [testMinistry, testMinistry2]
          .where((m) => approvedIds.contains(m.id))
          .toList(),
    );
  }

  @override
  Future<Result<void>> requestToJoin({
    required String userId,
    required String ministryId,
  }) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    memberships[ministryId] = MinistryMembership(
      ministryId: ministryId,
      status: MembershipStatus.pending,
    );
    return const Result.success(null);
  }

  @override
  Future<Result<void>> leaveMinistry({
    required String userId,
    required String ministryId,
  }) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    memberships.remove(ministryId);
    return const Result.success(null);
  }

  @override
  Future<Result<List<MinistryMember>>> getMinistryMembers(
    String ministryId,
  ) async {
    getMinistryMembersCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(membersToReturn);
  }

  @override
  Future<Result<void>> decideMembership({
    required String ministryId,
    required String userId,
    required String decidedBy,
    required bool approve,
  }) async {
    decideMembershipCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> removeMember({
    required String ministryId,
    required String userId,
  }) async {
    removeMemberCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> createMinistry(Map<String, dynamic> data) async {
    lastSaveArgs = (id: null, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> updateMinistry(
    String ministryId,
    Map<String, dynamic> data,
  ) async {
    lastSaveArgs = (id: ministryId, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteMinistry(String ministryId) async {
    lastDeletedMinistryId = ministryId;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  int pendingMembershipCountToReturn = 0;

  @override
  Future<Result<int>> getPendingMembershipCount() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(pendingMembershipCountToReturn);
  }
}
