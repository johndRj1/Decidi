import 'package:flutter/material.dart';

import '../../core/utils/scoring.dart';
import '../../models/decision.dart';
import '../../widgets/common.dart';
import 'comparison_editor_screen.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.decision});
  final Decision decision;

  @override
  Widget build(BuildContext context) {
    final ranked = rank(decision.options, decision.criteria);
    final best = winners(ranked);
    final text = Theme.of(context).textTheme;
    final weights = decision.criteria.fold<int>(0, (s, c) => s + c.weight);
    return Scaffold(
      appBar: AppBar(title: Text(decision.title), actions: [
        IconButton(
          tooltip: 'Editar',
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
              builder: (_) => ComparisonEditorScreen(decision: decision))),
        ),
      ]),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text(best.length > 1 ? 'Empate segundo seus critérios' : 'Melhor segundo seus critérios'),
        Text(best.map((r) => r.option.name).join(' e '),
            style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        const Text(
            'A pontuação reflete os critérios, pesos e notas que você informou. '
            'Ela não garante que uma opção seja objetivamente superior.'),
        const SectionTitle('Comparativo'),
        for (final r in ranked)
          Semantics(
            label: '${r.option.name}: ${r.score.toStringAsFixed(1)} de 10',
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${r.option.name} — ${r.score.toStringAsFixed(1)}'),
                const SizedBox(height: 4),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: r.score / 10),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOut,
                  builder: (_, v, __) => LinearProgressIndicator(
                      value: v, minHeight: 14, borderRadius: BorderRadius.circular(8)),
                ),
              ]),
            ),
          ),
        const SectionTitle('Ranking'),
        for (final r in ranked)
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${ranked.indexWhere((x) => x.score == r.score) + 1}º  ${r.option.name}',
                  style: text.titleMedium),
              Text('Vantagens: ${r.pros.isEmpty ? 'nenhuma nota alta' : r.pros.join(', ')}'),
              Text('Desvantagens: ${r.cons.isEmpty ? 'nenhuma nota baixa' : r.cons.join(', ')}'),
              if (r.highlights.isNotEmpty) Text('Destaque em: ${r.highlights.join(', ')}'),
              if (r.option.notes.isNotEmpty) Text('Observações: ${r.option.notes}'),
            ]),
          ),
        ExpansionTile(
          title: const Text('Como foi calculado?'),
          childrenPadding: const EdgeInsets.all(12),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Soma de (nota × peso), dividida pela soma dos pesos.'),
            for (final r in ranked)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('${r.option.name}: ('
                    '${decision.criteria.map((c) => '${r.option.scores[c.id]!.round()}×${c.weight}').join(' + ')}'
                    ') ÷ $weights = ${r.score.toStringAsFixed(2)}'),
              ),
          ],
        ),
      ]),
    );
  }
}
