import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/live_calls/domain/entities/admin_staff.dart';
import 'package:kingdom_platform/features/live_calls/domain/entities/call_request.dart';
import 'package:kingdom_platform/features/live_calls/domain/entities/group_call.dart';
import 'package:kingdom_platform/features/live_calls/domain/entities/group_call_participant.dart';
import 'package:kingdom_platform/features/live_calls/domain/repositories/live_calls_repository.dart';

const AdminStaff testAdminStaff = AdminStaff(id: 'admin-1', displayName: 'Pastor John');

final CallRequest testPendingCallRequest = CallRequest(
  id: 'req-1',
  requesterId: 'member-1',
  requesterName: 'Jane Doe',
  preferredTime: DateTime(2026, 9, 1, 10),
  reason: 'Need prayer counsel.',
  status: CallRequestStatus.pending,
);

final CallRequest testApprovedCallRequest = testPendingCallRequest.copyWith(
  id: 'req-2',
  status: CallRequestStatus.approved,
  assignedAdminId: testAdminStaff.id,
  assignedAdminName: testAdminStaff.displayName,
  scheduledTime: DateTime(2026, 9, 1, 10),
);

final GroupCall testGroupCall = GroupCall(
  id: 'group-1',
  title: 'Youth Prayer Night',
  createdBy: testAdminStaff.id,
  scheduledTime: DateTime(2026, 9, 2, 19),
  isOpen: false,
  status: GroupCallStatus.scheduled,
);

const GroupCallParticipant testPendingParticipant = GroupCallParticipant(
  userId: 'member-2',
  displayName: 'New Requester',
  status: GroupCallParticipantStatus.pending,
);

/// Hand-written test double — same pattern as `FakeMinistriesRepository`.
class FakeLiveCallsRepository implements LiveCallsRepository {
  FakeLiveCallsRepository({this.failureToReturn});

  Failure? failureToReturn;

  List<AdminStaff> adminStaffToReturn = [testAdminStaff];
  List<CallRequest> myCallRequestsToReturn = [testPendingCallRequest];
  CallRequest? callRequestToReturn;
  List<CallRequest> adminCallRequestsToReturn = [testPendingCallRequest];
  List<GroupCall> groupCallsToReturn = [testGroupCall];
  GroupCall? groupCallToReturn;
  GroupCallParticipant? myParticipationToReturn;
  List<GroupCallParticipant> groupCallParticipantsToReturn = [testPendingParticipant];
  int pendingGroupCallParticipantCountToReturn = 0;

  int requestCallCallCount = 0;
  int cancelCallRequestCallCount = 0;
  int decideCallRequestCallCount = 0;
  int rescheduleCallRequestCallCount = 0;
  int assignCallRequestCallCount = 0;
  int markCallStartedCallCount = 0;
  int markCallEndedCallCount = 0;
  int getMyCallRequestsCallCount = 0;
  int getAdminCallRequestsCallCount = 0;

  int joinOrRequestGroupCallCallCount = 0;
  int leaveGroupCallCallCount = 0;
  int decideGroupCallParticipantCallCount = 0;
  int createGroupCallCallCount = 0;
  int updateGroupCallCallCount = 0;
  int cancelGroupCallCallCount = 0;
  int markGroupCallStartedCallCount = 0;
  int endGroupCallCallCount = 0;
  int getGroupCallDetailCallCount = 0;
  int getGroupCallsCallCount = 0;
  int getMyParticipationCallCount = 0;
  int getGroupCallParticipantsCallCount = 0;

  ({String? id, Map<String, dynamic> data})? lastGroupCallSaveArgs;

  @override
  Future<Result<List<AdminStaff>>> getAdminStaff() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(adminStaffToReturn);
  }

  @override
  Future<Result<List<CallRequest>>> getMyCallRequests(String userId) async {
    getMyCallRequestsCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(myCallRequestsToReturn);
  }

  @override
  Future<Result<CallRequest>> getCallRequest(String requestId) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(callRequestToReturn ?? testPendingCallRequest);
  }

  @override
  Future<Result<void>> requestCall({
    required String requesterId,
    required DateTime preferredTime,
    required String reason,
    String? assignedAdminId,
  }) async {
    requestCallCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> cancelCallRequest({
    required String requestId,
    required String requesterId,
  }) async {
    cancelCallRequestCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<List<CallRequest>>> getAdminCallRequests() async {
    getAdminCallRequestsCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(adminCallRequestsToReturn);
  }

  @override
  Future<Result<void>> decideCallRequest({
    required String requestId,
    required String decidedBy,
    required bool approve,
    String? assignedAdminId,
    DateTime? scheduledTime,
  }) async {
    decideCallRequestCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> rescheduleCallRequest({
    required String requestId,
    required DateTime newTime,
  }) async {
    rescheduleCallRequestCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> assignCallRequest({
    required String requestId,
    required String adminId,
  }) async {
    assignCallRequestCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> markCallStarted(String requestId) async {
    markCallStartedCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> markCallEnded(String requestId) async {
    markCallEndedCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<List<GroupCall>>> getGroupCalls() async {
    getGroupCallsCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(groupCallsToReturn);
  }

  @override
  Future<Result<GroupCall>> getGroupCall(String groupCallId) async {
    getGroupCallDetailCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(groupCallToReturn ?? testGroupCall);
  }

  @override
  Future<Result<GroupCallParticipant?>> getMyParticipation({
    required String groupCallId,
    required String userId,
  }) async {
    getMyParticipationCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(myParticipationToReturn);
  }

  @override
  Future<Result<void>> joinOrRequestGroupCall({
    required String groupCallId,
    required String userId,
    required bool isOpenSession,
  }) async {
    joinOrRequestGroupCallCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    myParticipationToReturn = GroupCallParticipant(
      userId: userId,
      displayName: 'You',
      status: isOpenSession
          ? GroupCallParticipantStatus.approved
          : GroupCallParticipantStatus.pending,
    );
    return const Result.success(null);
  }

  @override
  Future<Result<void>> leaveGroupCall({
    required String groupCallId,
    required String userId,
  }) async {
    leaveGroupCallCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    myParticipationToReturn = null;
    return const Result.success(null);
  }

  @override
  Future<Result<List<GroupCallParticipant>>> getGroupCallParticipants(
    String groupCallId,
  ) async {
    getGroupCallParticipantsCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(groupCallParticipantsToReturn);
  }

  @override
  Future<Result<void>> decideGroupCallParticipant({
    required String groupCallId,
    required String userId,
    required String decidedBy,
    required bool approve,
  }) async {
    decideGroupCallParticipantCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> createGroupCall(Map<String, dynamic> data) async {
    createGroupCallCallCount++;
    lastGroupCallSaveArgs = (id: null, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> updateGroupCall(
    String groupCallId,
    Map<String, dynamic> data,
  ) async {
    updateGroupCallCallCount++;
    lastGroupCallSaveArgs = (id: groupCallId, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> cancelGroupCall(String groupCallId) async {
    cancelGroupCallCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> markGroupCallStarted(String groupCallId) async {
    markGroupCallStartedCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> endGroupCall(String groupCallId) async {
    endGroupCallCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<int>> getPendingGroupCallParticipantCount() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(pendingGroupCallParticipantCountToReturn);
  }
}
