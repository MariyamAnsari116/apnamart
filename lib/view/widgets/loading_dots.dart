import 'dart:async';
import 'package:flutter/material.dart';

// Three dots for the splash screen. Every 300 ms the next dot becomes bright.
class LoadingDots extends StatefulWidget {
  const LoadingDots({super.key});

  @override
  State<LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots> {
  int activeDot = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(milliseconds: 300), (t) {
      setState(() {
        activeDot = (activeDot + 1) % 3; // 0, 1, 2, 0, 1, 2 ...
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < 3; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i == activeDot ? Colors.white : const Color(0x66FFFFFF),
            ),
          ),
      ],
    );
  }
}
