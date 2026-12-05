import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/routing.dart';
import 'core/theme.dart';

/// Application entry point.
///
/// ProviderScope is the root of the Riverpod dependency/state-management
/// hierarchy. All providers used by the application are descendants of it.
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    const ProviderScope(
      child: LeafDiseaseApp(),
    ),
  );
}

/// Root widget of the LeafCare AI (Leaf Disease Detection) application.
class LeafDiseaseApp extends StatelessWidget {
  const LeafDiseaseApp({
    super.key,
    this.router,
  });

  /// Optional router override for isolated widget testing.
  final GoRouter? router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'LeafCare AI',
      debugShowCheckedModeBanner: false,

      // Centralized application design system.
      theme: AppTheme.lightTheme,

      // Centralized application navigation.
      routerConfig: router ?? appRouter,
    );
  }
}