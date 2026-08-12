import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/giving/domain/entities/gift.dart';
import 'package:kingdom_platform/features/giving/presentation/widgets/gift_history_tile.dart';

import '../../fakes/fake_giving_repository.dart';

void main() {
  Widget wrap(Gift gift) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: GiftHistoryTile(gift: gift)),
    );
  }

  testWidgets('renders the fund name, amount, and succeeded status', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(testGift));
    await tester.pumpAndSettle();

    expect(find.text('Tithe'), findsOneWidget);
    expect(find.text(r'$50.00'), findsOneWidget);
    expect(find.text('Succeeded'), findsOneWidget);
  });

  testWidgets('renders a pending status for a pending gift', (tester) async {
    final pendingGift = testGift.copyWith(status: GiftStatus.pending);
    await tester.pumpWidget(wrap(pendingGift));
    await tester.pumpAndSettle();

    expect(find.text('Pending'), findsOneWidget);
  });
}
