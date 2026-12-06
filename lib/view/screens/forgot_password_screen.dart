import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_validators.dart';
import '../components/custom_buttons.dart';
import '../components/custom_textfields.dart';
import '../widgets/auth_banner.dart';
import '../widgets/auth_scaffold.dart';

// Firebase sends an email with a link to set a new password
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final formKey = GlobalKey<FormState>();
  TextEditingController emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthController>().clearMessages();
    });
  }

  Future<void> sendLink() async {
    if (!formKey.currentState!.validate()) return;
    await context.read<AuthController>().sendResetLink(emailController.text);
  }

  @override
  Widget build(BuildContext context) {
    AuthController auth = context.watch<AuthController>();

    return AuthScaffold(
      bottom: InkWell(
        onTap: () {
          Navigator.pop(context);
        },
        child: const Text(
          'Back to log in',
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary),
        ),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // lock icon
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(child: Image.asset(AppAssets.lock, width: 24, color: AppColors.primary)),
            ),
            const SizedBox(height: 16),
            const Text('Forgot password?', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text(
              'Enter the email linked to your account and we will send you a link to set a new password.',
              style: TextStyle(fontSize: 13, color: AppColors.textGrey, height: 1.45),
            ),
            const SizedBox(height: 22),
            CustomTextField(
              label: 'Email address',
              hint: 'you@example.com',
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              validator: AppValidators.email,
            ),
            const SizedBox(height: 14),
            CustomButton(label: 'Send reset link', isLoading: auth.isLoading, onPressed: sendLink),
            const SizedBox(height: 16),
            if (auth.infoMessage != null) AuthBanner(message: auth.infoMessage!, isError: false),
            if (auth.errorMessage != null) AuthBanner(message: auth.errorMessage!),
          ],
        ),
      ),
    );
  }
}
