import 'package:flutter/material.dart';

class NouvellesCommandesPage extends StatelessWidget {
  const NouvellesCommandesPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("🆕 "), Text("Nouvelles commandes")],
      ),
    );
  }
}
