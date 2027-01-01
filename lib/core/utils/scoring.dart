import '../../models/decision.dart';

class RankedOption {
  RankedOption(this.option, this.score, this.pros, this.cons, this.highlights);
  final Alternative option;
  final double score;
  final List<String> pros;
  final List<String> cons;
  final List<String> highlights;
}

/// Soma de (nota × peso) dividida pela soma dos pesos.
double weightedScore(Alternative option, List<Criterion> criteria) {
  var total = 0.0;
  var weights = 0;
  for (final c in criteria) {
    final score = option.scores[c.id];
    if (score == null) {
      throw StateError('Falta a nota de "${option.name}" em "${c.name}".');
    }
    total += score * c.weight;
    weights += c.weight;
  }
  if (weights <= 0) throw StateError('Adicione pelo menos um critério.');
  return total / weights;
}

List<RankedOption> rank(List<Alternative> options, List<Criterion> criteria) {
  final ranked = options.map((o) {
    final score = weightedScore(o, criteria);
    final pros = <String>[], cons = <String>[], highlights = <String>[];
    for (final c in criteria) {
      final mine = o.scores[c.id]!;
      final all = options.map((x) => x.scores[c.id]!).toList();
      final best = all.reduce((a, b) => a > b ? a : b);
      if (mine >= 7) pros.add('${c.name} (${mine.round()})');
      if (mine <= 4) cons.add('${c.name} (${mine.round()})');
      if (mine == best && all.any((v) => v < best)) highlights.add(c.name);
    }
    return RankedOption(o, score, pros, cons, highlights);
  }).toList();
  ranked.sort((a, b) => b.score.compareTo(a.score));
  return ranked;
}

List<RankedOption> winners(List<RankedOption> ranked) =>
    ranked.where((r) => (ranked.first.score - r.score).abs() < 1e-9).toList();
