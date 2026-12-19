import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// A bare page with a back arrow, for loading, error and not-found states of
/// full-screen detail pages.
class GSStatusPage extends StatelessWidget {
  const GSStatusPage({super.key, required this.child, this.center = true});

  final Widget child;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final Widget scroll = SingleChildScrollView(
      padding: EdgeInsets.all(
        center ? AppSpacing.xl : AppSpacing.screenHorizontal,
      ),
      child: child,
    );
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(),
      body: center ? Center(child: scroll) : scroll,
    );
  }
}
