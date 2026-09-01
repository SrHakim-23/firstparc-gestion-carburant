import 'package:flutter/material.dart';

class HistoriqueFacturesPage extends StatelessWidget {
  const HistoriqueFacturesPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("📜 "), Text("Historique factures")],
      ),
    );
  }
}
