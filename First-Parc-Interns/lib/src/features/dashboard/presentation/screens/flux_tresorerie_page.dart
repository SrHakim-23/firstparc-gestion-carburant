import 'package:flutter/material.dart';

class FluxTresoreriePage extends StatelessWidget {
  const FluxTresoreriePage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("💧 "), Text("Flux de trésorerie")],
      ),
    );
  }
}
