import 'package:flutter/material.dart';

class PaiementsPage extends StatelessWidget {
  const PaiementsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("💸 "), Text("Paiements")],
      ),
    );
  }
}
