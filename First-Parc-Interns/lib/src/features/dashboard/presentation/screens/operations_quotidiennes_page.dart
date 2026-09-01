import 'package:flutter/material.dart';

class OperationsQuotidiennesPage extends StatelessWidget {
  const OperationsQuotidiennesPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("🛠️ "), Text("Opérations quotidiennes")],
      ),
    );
  }
}
