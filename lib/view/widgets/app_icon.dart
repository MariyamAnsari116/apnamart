import 'package:flutter/material.dart';

// An icon from lib/assets/icons. The black icon gets the color we give.
class AppIcon extends StatelessWidget {
  final String path;
  final double size;
  final Color? color;

  const AppIcon(this.path, {super.key, this.size = 20, this.color});

  @override
  Widget build(BuildContext context) {
    return Image.asset(path, width: size, height: size, color: color);
  }
}

// A colored picture: from the app (lib/assets/images/...) or from the internet (https://...)
class AppImage extends StatelessWidget {
  final String path;
  final double size;

  const AppImage(this.path, {super.key, this.size = 60});

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty) {
      return SizedBox(width: size, height: size);
    }
    if (path.startsWith('http')) {
      return Image.network(
        path,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => SizedBox(width: size, height: size),
      );
    }
    return Image.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => SizedBox(width: size, height: size),
    );
  }
}
