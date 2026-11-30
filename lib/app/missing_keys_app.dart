import 'package:flutter/material.dart';
import 'package:rango_app/app/theme/app_theme.dart';
import 'package:rango_app/core/theme/app_space.dart';

/// Shown instead of the app when it was built without the Firebase keys:
/// there is no made-up data to fall back to.
class MissingKeysApp extends StatelessWidget {
  const MissingKeysApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rango',
      theme: AppTheme.light,
      home: const Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(AppSpace.lg),
              child: Text(
                'Faltam as chaves do Firebase.\n\n'
                'Rode de novo com:\n'
                'flutter run --dart-define-from-file=env.json',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
