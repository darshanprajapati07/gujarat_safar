import 'package:flutter/material.dart';

/// Test banner placeholder.
class DevTestBanner extends StatelessWidget {
  const DevTestBanner(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
