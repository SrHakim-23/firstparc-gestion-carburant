import 'package:flutter/material.dart';

class SalesTrendChart extends StatelessWidget {
  const SalesTrendChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: Text(
          'Chart will be rendered here',
          style: TextStyle(color: Colors.blueGrey),
        ),
      ),
    );
  }
}
