/// Uma opção por linha, sem vazias nem repetidas.
List<String> parseOptions(String text) {
  final seen = <String>{};
  return text
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty && seen.add(l.toLowerCase()))
      .toList();
}

String? validateComparison(String title, List<String> options, List<String> criteria) {
  if (title.trim().isEmpty) return 'Dê um título à decisão.';
  final names = options.map((o) => o.trim().toLowerCase()).toList();
  if (names.length < 2) return 'Adicione pelo menos duas alternativas.';
  if (names.any((n) => n.isEmpty)) return 'Há uma alternativa sem nome.';
  if (names.toSet().length != names.length) return 'Há alternativas repetidas.';
  final crit = criteria.map((c) => c.trim().toLowerCase()).toList();
  if (crit.isEmpty) return 'Adicione pelo menos um critério.';
  if (crit.any((n) => n.isEmpty)) return 'Há um critério sem nome.';
  if (crit.toSet().length != crit.length) return 'Há critérios repetidos.';
  return null;
}
