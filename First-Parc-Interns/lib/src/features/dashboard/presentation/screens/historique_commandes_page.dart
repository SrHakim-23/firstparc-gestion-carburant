import 'package:flutter/material.dart';

class HistoriqueCommandesPage extends StatelessWidget {
  const HistoriqueCommandesPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("📜 "), Text("Historique")],
      ),
    );
  }
}
