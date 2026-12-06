import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../../utils/app_validators.dart';
import '../components/custom_buttons.dart';
import '../components/custom_textfields.dart';
import '../widgets/auth_banner.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/bottom_link_text.dart';
import '../widgets/country_code_box.dart';
import '../widgets/terms_checkbox.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final formKey = GlobalKey<FormState>();
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool agreeTerms = true;
  String termsError = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthController>().clearMessages();
    });
  }

  Future<void> register() async {
    if (!formKey.currentState!.validate()) return;
    if (!agreeTerms) {
      setState(() {
        termsError = 'Please accept the Terms of Service to continue.';
      });
      return;
    }
    setState(() {
      termsError = '';
    });

    // 1. make the account in Firebase Auth  2. save the profile in Firestore "users"
    bool ok = await context.read<AuthController>().register(
          nameController.text,
          emailController.text,
          phoneController.text.replaceAll(' ', ''),
          passwordController.text,
        );

    if (ok && mounted) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.main, (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    AuthController auth = context.watch<AuthController>();
    String error = termsError;
    if (auth.errorMessage != null) {
      error = auth.errorMessage!;
    }

    return AuthScaffold(
      bottom: BottomLinkText(
        text: 'Already have an account?',
        linkText: 'Log in',
        onTap: () {
          Navigator.pushReplacementNamed(context, AppRoutes.login);
        },
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            const Text('Create your account', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            const Text('It takes less than a minute.', style: TextStyle(fontSize: 13, color: AppColors.textGrey)),
            const SizedBox(height: 18),

            if (error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: AuthBanner(message: error),
              ),

            CustomTextField(
              label: 'Full name',
              hint: 'e.g. Ayesha Khan',
              controller: nameController,
              validator: AppValidators.fullName,
            ),
            const SizedBox(height: 14),
            CustomTextField(
              label: 'Email address',
              hint: 'you@example.com',
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              validator: AppValidators.email,
            ),
            const SizedBox(height: 14),

            // mobile number with the +92 box
            const Text('Mobile number', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CountryCodeBox(),
                const SizedBox(width: 8),
                Expanded(
                  child: CustomTextField(
                    hint: '300 1234567',
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    validator: AppValidators.mobile,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            CustomTextField(
              label: 'Password',
              hint: 'At least 8 characters',
              controller: passwordController,
              isPassword: true,
              helperText: 'Use letters and numbers. Minimum 8 characters.',
              validator: AppValidators.newPassword,
            ),
            const SizedBox(height: 12),
            TermsCheckbox(
              value: agreeTerms,
              onTap: () {
                setState(() {
                  agreeTerms = !agreeTerms;
                });
              },
            ),
            const SizedBox(height: 14),
            CustomButton(label: 'Create account', isLoading: auth.isLoading, onPressed: register),
          ],
        ),
      ),
    );
  }
}
