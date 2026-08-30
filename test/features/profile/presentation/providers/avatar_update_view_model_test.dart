import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/network/supabase_client_provider.dart';
import 'package:kingdom_platform/features/profile/presentation/providers/avatar_update_view_model.dart';

void main() {
  testWidgets(
    'updateAvatar surfaces a network Failure when Supabase is not configured',
    (tester) async {
      final container = ProviderContainer(
        overrides: [supabaseClientProvider.overrideWithValue(null)],
      )..listen(avatarUpdateViewModelProvider, (_, _) {});
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox(),
        ),
      );

      await container
          .read(avatarUpdateViewModelProvider.notifier)
          .updateAvatar(userId: 'u1', file: XFile('path/to/photo.jpg'));
      await tester.pumpAndSettle();

      final state = container.read(avatarUpdateViewModelProvider);
      expect(state.hasError, isTrue);
      expect(state.error, isA<NetworkFailure>());
    },
  );
}
