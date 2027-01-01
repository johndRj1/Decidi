import 'package:flutter/material.dart';

import '../../core/services/app_state.dart';
import '../../models/decision.dart';
import '../../widgets/common.dart';
import '../history/decision_tile.dart';
import 'comparison_editor_screen.dart';

class ComparisonListScreen extends StatelessWidget {
  const ComparisonListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = AppScope.of(context)
        .decisions
        .where((d) => d.mode == DecisionMode.comparison)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Comparar')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        FilledButton.icon(
          onPressed: () => push(context, const ComparisonEditorScreen()),
          icon: const Icon(Icons.add),
          label: const Text('Nova comparação'),
        ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          const EmptyState(Icons.balance, 'Nenhuma comparação ainda. Crie a primeira!'),
        for (final d in items) DecisionTile(d),
      ]),
    );
  }
}
