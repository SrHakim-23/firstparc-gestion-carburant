import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CompoundFilterPage extends StatefulWidget {
  @override
  State<CompoundFilterPage> createState() => _CompoundFilterPageState();
}

class _CompoundFilterPageState extends State<CompoundFilterPage> {
  // Sample data
  final List<Map<String, dynamic>> allProducts = [
    {
      'name': 'Laptop',
      'category': 'Electronics',
      'date': DateTime(2025, 10, 22),
    },
    {
      'name': 'Phone',
      'category': 'Electronics',
      'date': DateTime(2025, 10, 15),
    },
    {'name': 'Chair', 'category': 'Furniture', 'date': DateTime(2025, 9, 30)},
    {'name': 'Table', 'category': 'Furniture', 'date': DateTime(2025, 10, 10)},
    {'name': 'Shoes', 'category': 'Clothing', 'date': DateTime(2025, 10, 23)},
  ];

  // Filters
  String searchQuery = '';
  String selectedCategory = 'All';
  DateTime? startDate;
  DateTime? endDate;

  // Filtering logic
  List<Map<String, dynamic>> get filteredProducts {
    return allProducts.where((product) {
      final matchesSearch = product['name'].toString().toLowerCase().contains(
        searchQuery.toLowerCase(),
      );

      final matchesCategory =
          selectedCategory == 'All' || product['category'] == selectedCategory;

      final matchesDate =
          (startDate == null ||
              product['date'].isAfter(
                startDate!.subtract(const Duration(days: 1)),
              )) &&
          (endDate == null ||
              product['date'].isBefore(endDate!.add(const Duration(days: 1))));

      return matchesSearch && matchesCategory && matchesDate;
    }).toList();
  }

  Future<void> pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => startDate = picked);
  }

  Future<void> pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: endDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => endDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Filtre Composé Example'),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // 🔍 Search Field
            TextField(
              decoration: const InputDecoration(
                labelText: 'Search by product name',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => searchQuery = value),
            ),
            const SizedBox(height: 10),

            // 📂 Category Filter
            DropdownButtonFormField<String>(
              initialValue: selectedCategory,
              items: const [
                DropdownMenuItem(value: 'All', child: Text('All')),
                DropdownMenuItem(
                  value: 'Electronics',
                  child: Text('Electronics'),
                ),
                DropdownMenuItem(value: 'Furniture', child: Text('Furniture')),
                DropdownMenuItem(value: 'Clothing', child: Text('Clothing')),
              ],
              onChanged: (value) => setState(() => selectedCategory = value!),
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),

            // 📅 Date Range
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.date_range),
                    label: Text(
                      startDate == null
                          ? 'Start Date'
                          : DateFormat('yyyy-MM-dd').format(startDate!),
                    ),
                    onPressed: pickStartDate,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.date_range),
                    label: Text(
                      endDate == null
                          ? 'End Date'
                          : DateFormat('yyyy-MM-dd').format(endDate!),
                    ),
                    onPressed: pickEndDate,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),
            const Divider(),

            // 📋 Filtered Results
            Expanded(
              child:
                  filteredProducts.isEmpty
                      ? const Center(child: Text('No matching results found.'))
                      : ListView.builder(
                        itemCount: filteredProducts.length,
                        itemBuilder: (context, index) {
                          final product = filteredProducts[index];
                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.shopping_bag),
                              title: Text(product['name']),
                              subtitle: Text(
                                '${product['category']} — ${DateFormat('yyyy-MM-dd').format(product['date'])}',
                              ),
                            ),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
