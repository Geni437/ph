import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/prayer_wall/data/repositories/prayer_wall_repository_impl.dart';
import 'package:kingdom_platform/features/prayer_wall/domain/entities/prayer_wall_post.dart';
import 'package:kingdom_platform/features/prayer_wall/presentation/widgets/prayer_wall_post_tile.dart';
import 'package:kingdom_platform/features/profile/domain/entities/profile.dart';
import 'package:kingdom_platform/features/profile/presentation/providers/current_profile_provider.dart';

import '../../fakes/fake_prayer_wall_repository.dart';

void main() {
  Widget wrap({
    required bool isAdmin,
    required FakePrayerWallRepository repository,
    required PrayerWallPost post,
  }) {
    return ProviderScope(
      overrides: [
        prayerWallRepositoryProvider.overrideWithValue(repository),
        currentUserIdProvider.overrideWithValue('u1'),
        currentProfileProvider.overrideWith(
          (ref) async => Profile(
            id: 'u1',
            displayName: 'Test User',
            role: isAdmin ? UserRole.admin : UserRole.member,
          ),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: PrayerWallPostTile(post: post)),
      ),
    );
  }

  testWidgets('shows "Anonymous" for an anonymous post', (tester) async {
    await tester.pumpWidget(
      wrap(
        isAdmin: false,
        repository: FakePrayerWallRepository(),
        post: testAnonymousWallPost,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Anonymous'), findsOneWidget);
  });

  testWidgets('shows the poster name and praying count for a named post', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        isAdmin: false,
        repository: FakePrayerWallRepository(),
        post: testWallPost,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jane Doe'), findsOneWidget);
    expect(find.text('Praying (2)'), findsOneWidget);
  });

  testWidgets('tapping the reaction button reacts and then disables it', (
    tester,
  ) async {
    final repository = FakePrayerWallRepository();
    await tester.pumpWidget(
      wrap(isAdmin: false, repository: repository, post: testWallPost),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Praying (2)'));
    await tester.pumpAndSettle();

    expect(repository.reactedPostIds, contains(testWallPost.id));

    final TextButton button = tester.widget(find.byType(TextButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('a non-admin sees no delete button', (tester) async {
    await tester.pumpWidget(
      wrap(
        isAdmin: false,
        repository: FakePrayerWallRepository(),
        post: testWallPost,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Delete post'), findsNothing);
  });

  testWidgets(
    'an admin sees a delete button that opens a confirm sheet before '
    'deleting',
    (tester) async {
      final repository = FakePrayerWallRepository();
      await tester.pumpWidget(
        wrap(isAdmin: true, repository: repository, post: testWallPost),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Delete post'));
      await tester.pumpAndSettle();

      expect(find.text('Delete post?'), findsOneWidget);
      expect(repository.deletePostCallCount, 0);

      // The destructive confirm action is an ElevatedButton, not the
      // TextButton an AlertDialog would use.
      await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(repository.deletePostCallCount, 1);
      expect(repository.lastDeletedPostId, testWallPost.id);
    },
  );
}
