import 'package:flutter/material.dart';
import '../../models/welcome_tile.dart';
import 'app_icon.dart';

// One colored picture tile on the Welcome screen
class WelcomeTileCard extends StatelessWidget {
  final WelcomeTile tile;
  final double height;

  const WelcomeTileCard({super.key, required this.tile, this.height = 118});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: tile.color,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(22),
          topRight: Radius.circular(22),
          bottomLeft: Radius.circular(6),
          bottomRight: Radius.circular(6),
        ),
      ),
      child: Center(child: AppImage(tile.illustration, size: 64)),
    );
  }
}
