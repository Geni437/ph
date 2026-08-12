import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/church_hub/presentation/widgets/greeting_header.dart';
import 'package:kingdom_platform/features/profile/domain/entities/profile.dart';
import 'package:kingdom_platform/features/profile/presentation/providers/current_profile_provider.dart';

void main() {
  testWidgets('shows the greeting with the profile name once loaded', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentProfileProvider.overrideWith(
            (ref) async => const Profile(
              id: 'u1',
              displayName: 'Ann',
              role: UserRole.member,
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: GreetingHeader()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Ann'), findsOneWidget);
  });

  testWidgets('falls back to just the greeting (no name) while loading', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentProfileProvider.overrideWith(
            (ref) => Completer<Profile>().future,
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: GreetingHeader()),
        ),
      ),
    );
    await tester.pump();

    final greetingText = tester.widget<Text>(find.byType(Text)).data;
    expect(greetingText, isNotNull);
    expect(greetingText, isNot(contains(',')));
  });
}
