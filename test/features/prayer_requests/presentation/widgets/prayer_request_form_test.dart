import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/ministries/data/repositories/ministries_repository_impl.dart';
import 'package:kingdom_platform/features/prayer_requests/data/repositories/prayer_requests_repository_impl.dart';
import 'package:kingdom_platform/features/prayer_requests/presentation/widgets/prayer_request_form.dart';

import '../../../ministries/fakes/fake_ministries_repository.dart';
import '../../fakes/fake_prayer_requests_repository.dart';

void main() {
  Widget wrap(FakePrayerRequestsRepository repository) {
    return ProviderScope(
      overrides: [
        prayerRequestsRepositoryProvider.overrideWithValue(repository),
        ministriesRepositoryProvider.overrideWithValue(
          FakeMinistriesRepository(),
        ),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: PrayerRequestForm()),
      ),
    );
  }

  testWidgets('renders the message field, anonymous toggle, and ministry '
      'chips', (tester) async {
    await tester.pumpWidget(wrap(FakePrayerRequestsRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Your prayer request'), findsOneWidget);
    expect(find.text('Submit anonymously'), findsOneWidget);
    expect(find.text('None'), findsOneWidget);
    expect(find.text(testMinistry.name), findsOneWidget);
  });

  testWidgets('shows a validation error when submitting an empty message', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(FakePrayerRequestsRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(find.text('Please write your prayer request.'), findsOneWidget);
  });

  testWidgets(
    'toggling anonymous and submitting sends isAnonymous: true',
    (tester) async {
      final repository = FakePrayerRequestsRepository();
      await tester.pumpWidget(wrap(repository));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField),
        'Please pray for me.',
      );
      await tester.tap(find.byType(Switch));
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      expect(repository.lastSubmitArgs?.isAnonymous, isTrue);
      expect(repository.lastSubmitArgs?.message, 'Please pray for me.');
    },
  );
}
