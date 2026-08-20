import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../widgets/request_call_form.dart';

class RequestCallScreen extends StatelessWidget {
  const RequestCallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PremiumScaffold(
      title: 'Request a Call',
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: RequestCallForm(onSubmitted: () => context.pop()),
          ),
        ),
      ),
    );
  }
}
