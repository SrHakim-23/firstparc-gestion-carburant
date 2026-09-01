import 'package:flutter/material.dart';
import 'package:flutter_dynamic_filter/flutter_dynamic_filter.dart';

class FilterPanel extends StatelessWidget {
  final ValueNotifier<List<FieldAdvancedFilter>> advancedFilter;

  const FilterPanel({super.key, required this.advancedFilter});

  @override
  Widget build(BuildContext context) {
    // Define fields for filtering based on your client data
    final codeField = Field(name: 'code', type: FieldType.Text);
    final intituleField = Field(name: 'intitule', type: FieldType.Text);
    final activiteField = Field(name: 'activite', type: FieldType.Text);
    final villeField = Field(name: 'ville', type: FieldType.Text);
    final regionField = Field(name: 'region', type: FieldType.Text);
    final matriculeFiscaleField = Field(
      name: 'matriculeFiscale',
      type: FieldType.Text,
    );
    final modeReglementField = Field(
      name: 'modeReglement',
      type: FieldType.Text,
    );
    final planComptableField = Field(
      name: 'planComptable',
      type: FieldType.Text,
    );
    final tauxRetenuField = Field(name: 'tauxRetenu', type: FieldType.Number);
    final mttTimbreField = Field(name: 'mttTimbre', type: FieldType.Number);
    final etatField = Field(name: 'etat', type: FieldType.Checkbox);
    final timbreField = Field(name: 'timbre', type: FieldType.Checkbox);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: AdvancedFilterAnchor.button(
        advancedFilter: advancedFilter,
        fields: [
          codeField,
          intituleField,
          activiteField,
          villeField,
          regionField,
          matriculeFiscaleField,
          modeReglementField,
          planComptableField,
          tauxRetenuField,
          mttTimbreField,
          etatField,
          timbreField,
        ],
        onChanged: (newFilter) {
          advancedFilter.value = newFilter;
        },
      ),
    );
  }
}
