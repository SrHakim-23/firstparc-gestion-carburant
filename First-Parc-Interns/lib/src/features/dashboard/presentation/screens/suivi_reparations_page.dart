import 'package:flutter/material.dart';

class SuiviReparationsPage extends StatelessWidget {
  const SuiviReparationsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("⏳ "), Text("Suivi des réparations")],
      ),
    );
  }
}
