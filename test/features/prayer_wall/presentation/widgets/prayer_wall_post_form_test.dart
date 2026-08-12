import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/prayer_wall/data/repositories/prayer_wall_repository_impl.dart';
import 'package:kingdom_platform/features/prayer_wall/presentation/widgets/prayer_wall_post_form.dart';

import '../../fakes/fake_prayer_wall_repository.dart';

void main() {
  Widget wrap(FakePrayerWallRepository repository, {VoidCallback? onSubmitted}) {
    return ProviderScope(
      overrides: [
        prayerWallRepositoryProvider.overrideWithValue(repository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: PrayerWallPostForm(onSubmitted: onSubmitted)),
      ),
    );
  }

  testWidgets('renders the message field and anonymous toggle', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(FakePrayerWallRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Your prayer request'), findsOneWidget);
    expect(find.text('Post anonymously'), findsOneWidget);
    expect(find.text('Post to Wall'), findsOneWidget);
  });

  testWidgets('shows a validation error when submitting an empty message', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(FakePrayerWallRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Post to Wall'));
    await tester.pumpAndSettle();

    expect(find.text('Please write your prayer request.'), findsOneWidget);
  });

  testWidgets(
    'toggling anonymous and submitting sends isAnonymous: true and '
    'calls onSubmitted',
    (tester) async {
      final repository = FakePrayerWallRepository();
      var submittedCalled = false;
      await tester.pumpWidget(
        wrap(repository, onSubmitted: () => submittedCalled = true),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField),
        'Please pray for me.',
      );
      await tester.tap(find.byType(Switch));
      await tester.tap(find.text('Post to Wall'));
      await tester.pumpAndSettle();

      expect(repository.lastSubmitArgs?.isAnonymous, isTrue);
      expect(repository.lastSubmitArgs?.message, 'Please pray for me.');
      expect(submittedCalled, isTrue);
    },
  );
}
