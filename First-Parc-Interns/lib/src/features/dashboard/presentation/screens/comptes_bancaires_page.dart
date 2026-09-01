import 'package:flutter/material.dart';

class ComptesBancairesPage extends StatelessWidget {
  const ComptesBancairesPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("🏦 "), Text("Comptes bancaires")],
      ),
    );
  }
}
