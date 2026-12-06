import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

// Green on/off switch
class AppSwitch extends StatelessWidget {
  final bool value;
  final Function(bool) onChanged;

  const AppSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: value,
      activeTrackColor: AppColors.primary,
      onChanged: onChanged,
    );
  }
}
