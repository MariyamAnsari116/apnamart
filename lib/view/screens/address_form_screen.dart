import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/address_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../models/address.dart';
import '../../models/user_model.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../components/custom_buttons.dart';
import '../components/custom_textfields.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/app_switch.dart';
import '../widgets/confirm_dialog.dart';

// Form to add a new address or edit an old one.
// If address is null -> new address. If not null -> edit.
class AddressFormScreen extends StatefulWidget {
  final Address? address;

  const AddressFormScreen({super.key, this.address});

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final formKey = GlobalKey<FormState>();
  TextEditingController streetController = TextEditingController();
  TextEditingController areaController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController postalController = TextEditingController();
  TextEditingController noteController = TextEditingController();

  List<String> labels = ['Home', 'Office', 'Other'];
  String selectedLabel = 'Home';
  bool isDefault = false;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    // when editing, fill the form with the old address
    if (widget.address != null) {
      Address old = widget.address!;
      streetController.text = old.street;
      areaController.text = old.area;
      cityController.text = old.city;
      postalController.text = old.postalCode;
      noteController.text = old.note;
      selectedLabel = old.label;
      isDefault = old.isDefault;
    }
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;

    // a new address gets the phone number of the user
    String phone = widget.address == null ? '' : widget.address!.phone;
    UserModel? user = context.read<AuthController>().user;
    if (widget.address == null && user != null && user.phone.isNotEmpty) {
      phone = '+92 ${user.phone}';
    }

    Address address = Address(
      id: widget.address == null ? '' : widget.address!.id, // empty id = new address
      label: selectedLabel,
      street: streetController.text.trim(),
      area: areaController.text.trim(),
      city: cityController.text.trim(),
      province: widget.address == null ? 'Punjab' : widget.address!.province,
      postalCode: postalController.text.trim(),
      note: noteController.text.trim(),
      phone: phone,
      isDefault: isDefault,
    );

    setState(() {
      isSaving = true;
    });
    try {
      await context.read<AddressController>().save(address); // saved in Firestore
      if (!mounted) return;
      AppSnackbar.success(context, 'Address saved successfully');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isSaving = false;
      });
      AppSnackbar.error(context, 'Could not save your address. Please try again.');
    }
  }

  // delete the address (only when editing)
  Future<void> deleteAddress() async {
    bool yes = await ConfirmDialog.show(
      context,
      'Remove address?',
      'Your ${widget.address!.label} address will be deleted.',
      'Delete',
    );
    if (!yes || !mounted) return;
    await context.read<AddressController>().delete(widget.address!);
    if (!mounted) return;
    AppSnackbar.success(context, 'Address removed');
    Navigator.pop(context); // close the form
  }

  @override
  Widget build(BuildContext context) {
    bool isEditing = widget.address != null;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 20, 8),
              child: Row(
                children: [
                  const CustomBackButton(),
                  const SizedBox(width: 8),
                  Text(
                    isEditing ? 'Edit address' : 'Add new address',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Home / Office / Other
                      const Text('Save as', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (String label in labels)
                            InkWell(
                              onTap: () {
                                setState(() {
                                  selectedLabel = label;
                                });
                              },
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                                decoration: BoxDecoration(
                                  color: label == selectedLabel ? AppColors.primary : Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: label == selectedLabel ? AppColors.primary : AppColors.border,
                                  ),
                                ),
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: label == selectedLabel ? Colors.white : AppColors.textDark,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      CustomTextField(
                        label: 'House no. and street',
                        hint: 'e.g. House 24, Street 7',
                        controller: streetController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your house no. and street.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        label: 'Area / neighbourhood',
                        hint: '',
                        controller: areaController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your area.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: CustomTextField(
                              label: 'City',
                              hint: 'Lahore',
                              controller: cityController,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Enter your city.';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CustomTextField(
                              label: 'Postal code',
                              hint: '54000',
                              controller: postalController,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        label: 'Delivery note (optional)',
                        hint: 'e.g. Ring the bell twice',
                        controller: noteController,
                      ),
                      const SizedBox(height: 16),

                      // default address switch
                      Row(
                        children: [
                          AppSwitch(
                            value: isDefault,
                            onChanged: (value) {
                              setState(() {
                                isDefault = value;
                              });
                            },
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Make this my default address',
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  // delete button only when editing
                  if (isEditing)
                    InkWell(
                      onTap: deleteAddress,
                      child: Container(
                        width: 52,
                        height: 52,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFF1CFCA), width: 1.2),
                        ),
                        child: Center(
                          child: Image.asset(AppAssets.trash, width: 18, color: AppColors.error),
                        ),
                      ),
                    ),
                  Expanded(
                    child: CustomButton(
                      label: isEditing ? 'Update address' : 'Save address',
                      isLoading: isSaving,
                      onPressed: save,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
