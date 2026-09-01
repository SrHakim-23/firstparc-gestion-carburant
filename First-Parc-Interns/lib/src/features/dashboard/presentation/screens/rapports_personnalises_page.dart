import 'package:flutter/material.dart';

class RapportsPersonnalisesPage extends StatelessWidget {
  const RapportsPersonnalisesPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("📋 "), Text("Rapports personnalisés")],
      ),
    );
  }
}
