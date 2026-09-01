import 'package:flutter/material.dart';

class RolesPermissionsPage extends StatelessWidget {
  const RolesPermissionsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text("🔒 "), Text("Rôles et permissions")],
      ),
    );
  }
}
