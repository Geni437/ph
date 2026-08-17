import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../giving/domain/entities/fund.dart';
import '../widgets/fund_admin_form.dart';

class FundAdminFormScreen extends StatelessWidget {
  const FundAdminFormScreen({this.existingFund, super.key});

  final Fund? existingFund;

  @override
  Widget build(BuildContext context) {
    final bool isEditing = existingFund != null;
    return Scaffold(
      appBar: PremiumAppBar(title: isEditing ? 'Edit Fund' : 'New Fund'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: FundAdminForm(
              existingFund: existingFund,
              onSaved: () => context.pop(),
            ),
          ),
        ),
      ),
    );
  }
}
