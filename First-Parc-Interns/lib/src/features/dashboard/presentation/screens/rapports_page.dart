import 'package:flutter/material.dart';

class RapportsPage extends StatelessWidget {
  const RapportsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("📊 "), Text("Rapports")],
      ),
    );
  }
}
