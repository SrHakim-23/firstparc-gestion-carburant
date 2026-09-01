import 'package:flutter/material.dart';

class ContratsPage extends StatelessWidget {
  const ContratsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("📝 "), Text("Contrats")],
      ),
    );
  }
}
