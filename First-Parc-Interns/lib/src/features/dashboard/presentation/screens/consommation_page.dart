import 'package:flutter/material.dart';

class ConsommationPage extends StatelessWidget {
  const ConsommationPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("⛽ "), Text("Consommation")],
      ),
    );
  }
}
