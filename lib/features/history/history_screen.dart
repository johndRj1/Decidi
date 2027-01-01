import 'package:flutter/material.dart';

import '../../core/services/app_state.dart';
import '../../widgets/common.dart';
import 'decision_tile.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryState();
}

class _HistoryState extends State<HistoryScreen> {
  String _query = '';
  bool _favorites = false;

  @override
  Widget build(BuildContext context) {
    final items = AppScope.of(context)
        .decisions
        .where((d) => !_favorites || d.favorite)
        .where((d) => d.title.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Histórico')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration:
              const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Buscar'),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: FilterChip(
            label: const Text('Só favoritas'),
            selected: _favorites,
            onSelected: (v) => setState(() => _favorites = v),
          ),
        ),
        const SizedBox(height: 8),
        if (items.isEmpty) const EmptyState(Icons.history, 'Nada por aqui ainda.'),
        for (final d in items) DecisionTile(d, key: ValueKey(d.id)),
      ]),
    );
  }
}
