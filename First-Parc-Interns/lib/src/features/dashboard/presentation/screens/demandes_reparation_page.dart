import 'package:flutter/material.dart';

class DemandesReparationPage extends StatelessWidget {
  const DemandesReparationPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("🔧 "), Text("Demandes de réparation")],
      ),
    );
  }
}
