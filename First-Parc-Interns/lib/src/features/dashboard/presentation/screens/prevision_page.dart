import 'package:flutter/material.dart';

class PrevisionsPage extends StatelessWidget {
  const PrevisionsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("🔮 "), Text("Prévisions")],
      ),
    );
  }
}
