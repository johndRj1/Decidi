import 'dart:math';

import 'package:decidi/core/utils/randomizer.dart';
import 'package:decidi/core/utils/scoring.dart';
import 'package:decidi/core/utils/validators.dart';
import 'package:decidi/models/decision.dart';
import 'package:decidi/repositories/decision_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  final criteria = [
    Criterion(id: 'p', name: 'Preço', weight: 5),
    Criterion(id: 'q', name: 'Qualidade', weight: 4),
  ];
  final a = Alternative(id: 'a', name: 'A', scores: {'p': 9, 'q': 6});
  final b = Alternative(id: 'b', name: 'B', scores: {'p': 5, 'q': 10});

  test('pontuação ponderada', () {
    expect(weightedScore(a, criteria), closeTo((9 * 5 + 6 * 4) / 9, 1e-9));
  });

  test('ranking, destaques e empate', () {
    final ranked = rank([b, a], criteria);
    expect(ranked.first.option.name, 'A');
    expect(ranked.first.highlights, ['Preço']);
    expect(winners(rank([a, Alternative(id: 'c', name: 'C', scores: a.scores)], criteria)),
        hasLength(2));
  });

  test('nota faltando gera erro', () {
    expect(() => weightedScore(Alternative(id: 'x', name: 'X'), criteria), throwsStateError);
  });

  test('sorteios respeitam limites e não repetem', () {
    final r = Randomizer(Random(1));
    final numbers = r.numbers(1, 10, 10);
    expect(numbers.toSet(), hasLength(10));
    expect(numbers.every((n) => n >= 1 && n <= 10), isTrue);
    expect(r.sample(['a', 'b', 'c'], 2).toSet(), hasLength(2));
    expect(() => r.numbers(5, 1, 1), throwsArgumentError);
    expect(() => r.pick(<String>[]), throwsArgumentError);
  });

  test('validação de formulários', () {
    expect(validateComparison('', ['a', 'b'], ['c']), isNotNull);
    expect(validateComparison('t', ['a'], ['c']), isNotNull);
    expect(validateComparison('t', ['a', 'A'], ['c']), isNotNull);
    expect(validateComparison('t', ['a', 'b'], ['c']), isNull);
    expect(parseOptions(' Pizza \n\npizza\nSushi'), ['Pizza', 'Sushi']);
  });

  test('SQLite salva, recupera e exclui', () async {
    sqfliteFfiInit();
    final repo =
        SqliteDecisionRepository(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
    final d = Decision(
        title: 'Notebook',
        mode: DecisionMode.comparison,
        options: [a, b],
        criteria: criteria);
    await repo.save(d);
    final loaded = (await repo.all()).single;
    expect(loaded.title, 'Notebook');
    expect(loaded.options.first.scores['p'], 9);
    await repo.delete(d.id);
    expect(await repo.all(), isEmpty);
    await repo.close();
  });
}
