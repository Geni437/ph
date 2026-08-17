import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kingdom_platform/features/auth/domain/entities/auth_status.dart';
import 'package:kingdom_platform/features/live_church/data/repositories/live_church_repository_impl.dart';
import 'package:kingdom_platform/features/live_church/presentation/screens/sermons_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../auth/fakes/fake_auth_repository.dart';
import '../../fakes/fake_live_church_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrap(FakeAuthRepository authRepository) {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepository),
        liveChurchRepositoryProvider.overrideWithValue(
          FakeLiveChurchRepository(),
        ),
      ],
      child: MaterialApp(theme: AppTheme.light, home: const SermonsScreen()),
    );
  }

  testWidgets('renders every sermon from the repository', (tester) async {
    final fakeAuthRepository = FakeAuthRepository();
    addTearDown(fakeAuthRepository.dispose);

    await tester.pumpWidget(wrap(fakeAuthRepository));
    fakeAuthRepository.emitAuthStatus(const AuthStatus.authenticated(testUser));
    await tester.pumpAndSettle();

    expect(find.text(testSermon.title), findsOneWidget);
    expect(find.text(testPodcastSermon.title), findsOneWidget);
    expect(find.text(testVideoOnlySermon.title), findsOneWidget);
  });

  testWidgets('switching to Podcasts hides video-only sermons', (
    tester,
  ) async {
    final fakeAuthRepository = FakeAuthRepository();
    addTearDown(fakeAuthRepository.dispose);

    await tester.pumpWidget(wrap(fakeAuthRepository));
    fakeAuthRepository.emitAuthStatus(const AuthStatus.authenticated(testUser));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Podcasts'));
    await tester.pumpAndSettle();

    expect(find.text(testSermon.title), findsOneWidget);
    expect(find.text(testPodcastSermon.title), findsOneWidget);
    expect(find.text(testVideoOnlySermon.title), findsNothing);
  });
}
