import 'package:flutter/material.dart';

import 'premium_app_bar.dart';

/// `Scaffold` + `PremiumAppBar` + scroll-aware elevation wired together
/// once, instead of every screen hand-wiring a `NotificationListener`
/// itself. Listens for any `ScrollNotification` bubbling up from
/// [body] (works regardless of whether the body is a `ListView`,
/// `SingleChildScrollView`, or a `Column` with a scrollable
/// descendant) and toggles the app bar's subtle shadow once the
/// content has scrolled out from under it.
class PremiumScaffold extends StatefulWidget {
  const PremiumScaffold({
    required this.title,
    required this.body,
    this.large = false,
    this.glass = false,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.resizeToAvoidBottomInset,
    this.backgroundColor,
    super.key,
  });

  final String title;
  final Widget body;
  final bool large;
  final bool glass;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool? resizeToAvoidBottomInset;
  final Color? backgroundColor;

  @override
  State<PremiumScaffold> createState() => _PremiumScaffoldState();
}

class _PremiumScaffoldState extends State<PremiumScaffold> {
  bool _elevated = false;

  bool _onScrollNotification(ScrollNotification notification) {
    final bool elevated = notification.metrics.pixels > 0;
    if (elevated != _elevated) {
      setState(() => _elevated = elevated);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.backgroundColor,
      resizeToAvoidBottomInset: widget.resizeToAvoidBottomInset,
      appBar: PremiumAppBar(
        title: widget.title,
        large: widget.large,
        glass: widget.glass,
        actions: widget.actions,
        leading: widget.leading,
        automaticallyImplyLeading: widget.automaticallyImplyLeading,
        elevated: _elevated,
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScrollNotification,
        child: widget.body,
      ),
      floatingActionButton: widget.floatingActionButton,
      bottomNavigationBar: widget.bottomNavigationBar,
    );
  }
}
