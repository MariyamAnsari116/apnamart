import 'package:flutter/material.dart';
import '../components/custom_buttons.dart';

// The same layout for Login, Register and Forgot password:
// back button on top, the form in the middle, a link at the bottom.
class AuthScaffold extends StatelessWidget {
  final Widget child;
  final Widget? bottom;

  const AuthScaffold({super.key, required this.child, this.bottom});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CustomBackButton(),
                    const SizedBox(height: 16),
                    child,
                  ],
                ),
              ),
            ),
            if (bottom != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: bottom,
              ),
          ],
        ),
      ),
    );
  }
}
