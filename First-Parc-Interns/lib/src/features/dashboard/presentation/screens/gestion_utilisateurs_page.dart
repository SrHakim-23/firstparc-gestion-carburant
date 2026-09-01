import 'package:flutter/material.dart';

class GestionUtilisateursPage extends StatelessWidget {
  const GestionUtilisateursPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("👥 "), Text("Gestion des utilisateurs")],
      ),
    );
  }
}
