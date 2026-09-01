import 'package:flutter/material.dart';

import 'package:First_Parc_Web/src/core/constants/constants.dart';

class GroupsPage extends StatefulWidget {
  const GroupsPage({super.key});

  @override
  State<GroupsPage> createState() => _GroupsPageState();
}

class _GroupsPageState extends State<GroupsPage> {
  final List<_UserGroup> _groups = [
    const _UserGroup(name: 'Admin', description: 'Administrateur principal'),
    const _UserGroup(name: 'Achat', description: 'Gestion des achats'),
    const _UserGroup(name: 'Exploitation', description: 'Suivi exploitation'),
    const _UserGroup(name: 'Maint Carb', description: 'Maintenance carburant'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[50],
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGroupsTable(context),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupsTable(BuildContext context) {
    final columns = [
      'Liste des groupes',
      'Description',
      'Actions',
    ];

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Liste des groupes',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                FilledButton.icon(
                  onPressed: () => _showGroupDialog(),
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryColor,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  ),
                  icon: const Icon(Icons.person_add_alt_1_outlined),
                  label: const Text('Ajouter un utilisateur'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStatePropertyAll(
                  Colors.blueGrey[50],
                ),
                columns: columns
                    .map(
                      (c) => DataColumn(
                        label: Text(
                          c,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    )
                    .toList(),
                rows: _groups
                    .asMap()
                    .entries
                    .map(
                      (entry) => DataRow(
                        cells: [
                          DataCell(
                            Text(
                              entry.value.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              entry.value.description,
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ),
                          DataCell(
                            Row(
                              children: [
                                TextButton.icon(
                                  onPressed: () => _showGroupDialog(
                                    editIndex: entry.key,
                                  ),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    foregroundColor: primaryColor,
                                  ),
                                  icon: const Icon(Icons.edit_outlined, size: 16),
                                  label: const Text('Modifier'),
                                ),
                                const SizedBox(width: 8),
                                TextButton.icon(
                                  onPressed: () => _confirmDelete(entry.key),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    foregroundColor: Colors.red.shade400,
                                  ),
                                  icon: const Icon(Icons.delete_outline, size: 16),
                                  label: const Text('Supprimer'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showGroupDialog({int? editIndex}) async {
    final bool isEditing = editIndex != null;
    final int? targetIndex = editIndex;
    final TextEditingController nameController = TextEditingController(
      text: targetIndex != null ? _groups[targetIndex].name : '',
    );
    final TextEditingController descriptionController = TextEditingController(
      text: targetIndex != null ? _groups[targetIndex].description : '',
    );
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    final _UserGroup? result = await showDialog<_UserGroup>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEditing ? 'Modifier le groupe' : 'Ajouter un groupe'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nom du groupe',
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Champ requis' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Champ requis' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(context).pop(
                    _UserGroup(
                      name: nameController.text.trim(),
                      description: descriptionController.text.trim(),
                    ),
                  );
                }
              },
              child: Text(isEditing ? 'Enregistrer' : 'Ajouter'),
            ),
          ],
        );
      },
    );

    if (result == null) return;

    setState(() {
      if (targetIndex != null) {
        _groups[targetIndex] = result;
      } else {
        _groups.add(result);
      }
    });
  }

  Future<void> _confirmDelete(int index) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Supprimer le groupe ?'),
          content: Text(
            'Voulez-vous supprimer "${_groups[index].name}" ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade500,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    setState(() {
      _groups.removeAt(index);
    });
  }
}

class _UserGroup {
  const _UserGroup({
    required this.name,
    required this.description,
  });

  final String name;
  final String description;
}

