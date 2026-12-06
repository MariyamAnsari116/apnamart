import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_theme.dart';

// Shown instead of the app when Firebase can not start
// (for example when "flutterfire configure" was not run yet).
class FirebaseSetupApp extends StatelessWidget {
  final String error;

  const FirebaseSetupApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Apna Mart',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: FirebaseSetupScreen(error: error),
    );
  }
}

class FirebaseSetupScreen extends StatelessWidget {
  final String error;

  const FirebaseSetupScreen({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    List<String> steps = [
      'Create a Firebase project and enable Email/Password sign-in and Cloud Firestore.',
      'In this folder run:  dart pub global activate flutterfire_cli',
      'Then run:  flutterfire configure --platforms=android,web',
      'Deploy the rules and seed the catalog (README.md, steps 5-6).',
      'Stop the app completely and run it again.',
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text('Finish Firebase setup', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text(
              'Apna Mart uses Firebase Authentication and Cloud Firestore, '
              'but this build is not connected to a Firebase project yet.',
              style: TextStyle(fontSize: 13, color: AppColors.textGrey, height: 1.45),
            ),
            const SizedBox(height: 20),
            for (int i = 0; i < steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SelectableText(steps[i], style: const TextStyle(fontSize: 13, height: 1.4)),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.errorLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SelectableText(
                'Details: $error',
                style: const TextStyle(fontSize: 11.5, color: AppColors.error, height: 1.35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
