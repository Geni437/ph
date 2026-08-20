// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_staff_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every admin, for the "which pastor/minister" picker on the
/// request-a-call form and the admin assign action. Backed by the
/// `profiles_select_admin_staff` RLS carve-out — there's no separate
/// staff role in this schema, any admin is call-eligible.

@ProviderFor(adminStaff)
final adminStaffProvider = AdminStaffProvider._();

/// Every admin, for the "which pastor/minister" picker on the
/// request-a-call form and the admin assign action. Backed by the
/// `profiles_select_admin_staff` RLS carve-out — there's no separate
/// staff role in this schema, any admin is call-eligible.

final class AdminStaffProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AdminStaff>>,
          List<AdminStaff>,
          FutureOr<List<AdminStaff>>
        >
    with $FutureModifier<List<AdminStaff>>, $FutureProvider<List<AdminStaff>> {
  /// Every admin, for the "which pastor/minister" picker on the
  /// request-a-call form and the admin assign action. Backed by the
  /// `profiles_select_admin_staff` RLS carve-out — there's no separate
  /// staff role in this schema, any admin is call-eligible.
  AdminStaffProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminStaffProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminStaffHash();

  @$internal
  @override
  $FutureProviderElement<List<AdminStaff>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AdminStaff>> create(Ref ref) {
    return adminStaff(ref);
  }
}

String _$adminStaffHash() => r'6cddafefbe334714654926ba0c248e5831dff4d2';
