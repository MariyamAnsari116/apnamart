import 'dart:async';
import 'package:flutter/material.dart';
import '../../utils/formatters.dart';

// A timer that counts down every second (for flash deals).
// It starts at 02:14:09 and starts again when it reaches 0.
// "builder" is a function that gets the time text and returns a widget.
class CountdownBuilder extends StatefulWidget {
  final Widget Function(String timeText) builder;

  const CountdownBuilder({super.key, required this.builder});

  @override
  State<CountdownBuilder> createState() => _CountdownBuilderState();
}

class _CountdownBuilderState extends State<CountdownBuilder> {
  int secondsLeft = 8049; // 2 hours 14 minutes 9 seconds
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() {
        secondsLeft--;
        if (secondsLeft <= 0) {
          secondsLeft = 8049;
        }
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel(); // stop the timer when the screen closes
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(Formatters.countdown(secondsLeft));
  }
}
