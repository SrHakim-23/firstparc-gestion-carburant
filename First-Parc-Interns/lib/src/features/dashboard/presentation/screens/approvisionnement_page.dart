import 'package:flutter/material.dart';

class ApprovisionnementPage extends StatelessWidget {
  const ApprovisionnementPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("📦 "), Text("Approvisionnement")],
      ),
    );
  }
}
