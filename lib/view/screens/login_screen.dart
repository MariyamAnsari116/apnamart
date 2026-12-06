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

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formKey = GlobalKey<FormState>();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // remove old messages from another screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthController>().clearMessages();
    });
  }

  Future<void> login() async {
    // 1. check the form (validators)
    if (!formKey.currentState!.validate()) return;

    // 2. login with Firebase (the controller shows loading and errors)
    bool ok = await context.read<AuthController>().login(emailController.text, passwordController.text);

    // 3. open the main screen and remove all old screens
    if (ok && mounted) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.main, (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    AuthController auth = context.watch<AuthController>();

    return AuthScaffold(
      bottom: BottomLinkText(
        text: 'New to Apna Mart?',
        linkText: 'Create an account',
        onTap: () {
          Navigator.pushReplacementNamed(context, AppRoutes.register);
        },
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            const Text('Welcome back', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text(
              'Log in to see your cart, saved addresses and past orders.',
              style: TextStyle(fontSize: 13, color: AppColors.textGrey, height: 1.45),
            ),
            const SizedBox(height: 18),

            // red error box (only when there is an error)
            if (auth.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: AuthBanner(message: auth.errorMessage!),
              ),

            CustomTextField(
              label: 'Email address',
              hint: 'you@example.com',
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              validator: AppValidators.email,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Password',
              hint: 'Enter your password',
              controller: passwordController,
              isPassword: true,
              validator: AppValidators.loginPassword,
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.forgotPassword);
                },
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Text('Forgot password?', style: TextStyle(fontSize: 11.5)),
                ),
              ),
            ),
            const SizedBox(height: 14),
            CustomButton(label: 'Log in', isLoading: auth.isLoading, onPressed: login),
          ],
        ),
      ),
    );
  }
}
