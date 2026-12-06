import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../models/user_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_validators.dart';
import '../../utils/formatters.dart';
import '../components/custom_buttons.dart';
import '../components/custom_textfields.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/country_code_box.dart';

// Change name, email and phone number.
// A new email needs a confirmation link (Firebase sends it).
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final formKey = GlobalKey<FormState>();
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // fill the boxes with the old data
    UserModel? user = context.read<AuthController>().user;
    if (user != null) {
      nameController.text = user.name;
      emailController.text = user.email;
      phoneController.text = user.phone;
    }
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;

    AuthController auth = context.read<AuthController>();
    bool ok = await auth.updateProfile(
      nameController.text,
      emailController.text,
      phoneController.text.replaceAll(' ', ''),
    );
    if (!mounted) return;

    if (!ok) {
      AppSnackbar.error(context, auth.errorMessage ?? 'Could not update your profile.');
      return;
    }
    // infoMessage is set when the email changed (confirmation link sent)
    AppSnackbar.success(context, auth.infoMessage ?? 'Profile updated successfully');
    Navigator.pop(context);
  }

  Future<void> changePassword() async {
    AuthController auth = context.read<AuthController>();
    bool ok = await auth.sendPasswordChangeLink();
    if (!mounted) return;
    if (ok) {
      AppSnackbar.success(context, 'We sent a password reset link to ${auth.user!.email}');
    } else {
      AppSnackbar.error(context, auth.errorMessage ?? 'Something went wrong. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    AuthController auth = context.watch<AuthController>();
    String name = auth.user == null ? '' : auth.user!.name;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(14, 8, 20, 8),
              child: Row(
                children: [
                  CustomBackButton(),
                  SizedBox(width: 8),
                  Text('Personal information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // big circle with the first letters of the name
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 84,
                              height: 84,
                              decoration: const BoxDecoration(color: AppColors.successLight, shape: BoxShape.circle),
                              child: Center(
                                child: Text(
                                  Formatters.initials(name),
                                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.primary),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: () {
                                AppSnackbar.info(context, 'Photo upload is coming soon');
                              },
                              child: const Text(
                                'Change photo',
                                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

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
                      const SizedBox(height: 16),

                      InkWell(
                        onTap: changePassword,
                        child: const Text(
                          'Change password',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: CustomButton(label: 'Save changes', isLoading: auth.isLoading, onPressed: save),
            ),
          ],
        ),
      ),
    );
  }
}
