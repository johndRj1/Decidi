import 'dart:math';

/// Sorteios feitos no próprio aparelho, sem IA e sem internet.
class Randomizer {
  Randomizer([Random? random]) : _random = random ?? Random.secure();
  final Random _random;

  int index(int length) {
    if (length <= 0) throw ArgumentError('Não há opções para sortear.');
    return _random.nextInt(length);
  }

  T pick<T>(List<T> items) => items[index(items.length)];

  /// Sorteia [count] itens sem repetição.
  List<T> sample<T>(List<T> items, int count) {
    if (count < 1 || count > items.length) {
      throw ArgumentError('Quantidade inválida para sortear.');
    }
    return (List<T>.of(items)..shuffle(_random)).sublist(0, count);
  }

  /// [count] inteiros distintos entre [min] e [max], inclusive.
  List<int> numbers(int min, int max, int count) {
    if (min > max) throw ArgumentError('O mínimo deve ser menor que o máximo.');
    final range = max - min + 1;
    if (range > 1000000000) throw ArgumentError('Intervalo grande demais.');
    if (count < 1 || count > range || count > 1000) {
      throw ArgumentError('Quantidade inválida para o intervalo.');
    }
    final result = <int>{};
    while (result.length < count) {
      // Para quantidades próximas do intervalo, o laço ainda termina (máx. 1000).
      result.add(min + _random.nextInt(range));
    }
    return result.toList();
  }
}
