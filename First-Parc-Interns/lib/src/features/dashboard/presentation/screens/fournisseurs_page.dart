import 'package:flutter/material.dart';

class FournisseursPage extends StatelessWidget {
  const FournisseursPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("🏬 "), Text("Fournisseurs")],
      ),
    );
  }
}
