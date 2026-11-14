// ============================================================================
// ARCHITECTURAL BOUNDARY NOTICE:
// Scope: Presentation / UI Layer (`lib/presentation/`).
// All previous pre-built UI widgets have been removed.
// This file is a clean, empty entrypoint reserved exclusively for the UI teammate.
// ============================================================================

import 'package:flutter/material.dart';

class StubScreen extends StatelessWidget {
  const StubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SizedBox.shrink(),
    );
  }
}
