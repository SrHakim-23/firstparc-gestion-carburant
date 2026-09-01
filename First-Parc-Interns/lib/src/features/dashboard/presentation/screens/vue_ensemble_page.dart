import 'package:flutter/material.dart';

class VueEnsemblePage extends StatelessWidget {
  const VueEnsemblePage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("👀 "), Text("Vue d'ensemble")],
      ),
    );
  }
}
