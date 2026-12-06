import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/address_controller.dart';
import '../../models/address.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../components/custom_buttons.dart';
import '../widgets/confirm_dialog.dart';

// List of saved addresses with Edit and Delete buttons (live from Firestore)
class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  Future<void> deleteAddress(BuildContext context, Address address) async {
    bool yes = await ConfirmDialog.show(
      context,
      'Delete address?',
      'Your ${address.label} address will be deleted.',
      'Delete',
    );
    if (yes && context.mounted) {
      context.read<AddressController>().delete(address);
    }
  }

  // address = null -> new address
  void openForm(BuildContext context, Address? address) {
    Navigator.pushNamed(context, AppRoutes.addressForm, arguments: address);
  }

  @override
  Widget build(BuildContext context) {
    List<Address> addresses = context.watch<AddressController>().addresses;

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
                  Text('My addresses', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            Expanded(
              child: addresses.isEmpty
                  ? const Center(
                      child: Text('No saved addresses yet', style: TextStyle(fontSize: 13, color: AppColors.textGrey)),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
                      itemCount: addresses.length,
                      itemBuilder: (context, index) {
                        return addressCard(context, addresses[index]);
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: CustomButton(
                label: '+  Add new address',
                onPressed: () {
                  openForm(context, null);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget addressCard(BuildContext context, Address address) {
    String icon = address.label == 'Office' ? AppAssets.building : AppAssets.home;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 14, offset: Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.successLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: Image.asset(icon, width: 17, color: AppColors.primary)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(address.label, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
              ),
              if (address.isDefault)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Default',
                    style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(address.line1(), style: const TextStyle(fontSize: 11, color: AppColors.textGrey, height: 1.5)),
          Text(address.line2(), style: const TextStyle(fontSize: 11, color: AppColors.textGrey, height: 1.5)),
          if (address.phone.isNotEmpty)
            Text(address.phone, style: const TextStyle(fontSize: 11, color: AppColors.textGrey, height: 1.5)),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.divider),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () {
                    openForm(context, address);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(AppAssets.edit, width: 14, color: AppColors.primary),
                      const SizedBox(width: 6),
                      const Text(
                        'Edit',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: TextButton(
                  onPressed: () {
                    deleteAddress(context, address);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(AppAssets.trash, width: 14, color: AppColors.error),
                      const SizedBox(width: 6),
                      const Text(
                        'Delete',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.error),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
