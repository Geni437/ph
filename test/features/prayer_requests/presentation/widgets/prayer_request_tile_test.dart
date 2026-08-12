import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/prayer_requests/domain/entities/prayer_request.dart';
import 'package:kingdom_platform/features/prayer_requests/domain/entities/prayer_request_status.dart';
import 'package:kingdom_platform/features/prayer_requests/presentation/widgets/prayer_request_tile.dart';

void main() {
  Widget wrap(PrayerRequest request) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: PrayerRequestTile(request: request)),
    );
  }

  testWidgets('renders the message and status label', (tester) async {
    final request = PrayerRequest(
      id: 'pr1',
      message: 'Please pray for my family.',
      status: PrayerRequestStatus.received,
      createdAt: DateTime(2026, 8),
    );

    await tester.pumpWidget(wrap(request));
    await tester.pumpAndSettle();

    expect(find.text('Please pray for my family.'), findsOneWidget);
    expect(find.text('Received'), findsOneWidget);
  });

  testWidgets('renders the ministry tag and admin reply when present', (
    tester,
  ) async {
    final request = PrayerRequest(
      id: 'pr1',
      message: 'Please pray for my family.',
      status: PrayerRequestStatus.answered,
      createdAt: DateTime(2026, 8),
      ministryName: 'Worship Team',
      adminReply: 'Praying for you and your family.',
    );

    await tester.pumpWidget(wrap(request));
    await tester.pumpAndSettle();

    expect(find.text('Answered'), findsOneWidget);
    expect(find.text('Worship Team'), findsOneWidget);
    expect(find.text('Praying for you and your family.'), findsOneWidget);
  });
}
