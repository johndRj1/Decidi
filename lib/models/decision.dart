enum DecisionMode {
  comparison('Comparação'),
  random('Sorteio');

  const DecisionMode(this.label);
  final String label;
}

class Criterion {
  Criterion({required this.id, required this.name, this.weight = 3});

  final String id;
  String name;
  int weight; // 1 a 5

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'weight': weight};

  factory Criterion.fromJson(Map<String, dynamic> j) => Criterion(
      id: j['id'] as String, name: j['name'] as String, weight: j['weight'] as int);
}

class Alternative {
  Alternative({required this.id, required this.name, this.notes = '', Map<String, double>? scores})
      : scores = scores ?? {};

  final String id;
  String name;
  String notes;
  final Map<String, double> scores; // idCritério -> nota 0..10

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'notes': notes, 'scores': scores};

  factory Alternative.fromJson(Map<String, dynamic> j) => Alternative(
        id: j['id'] as String,
        name: j['name'] as String,
        notes: j['notes'] as String? ?? '',
        scores: (j['scores'] as Map<String, dynamic>? ?? {})
            .map((k, v) => MapEntry(k, (v as num).toDouble())),
      );
}

int _sequence = 0;
String newId() => '${DateTime.now().microsecondsSinceEpoch}-${_sequence++}';

class Decision {
  Decision({
    String? id,
    required this.title,
    required this.mode,
    this.description = '',
    this.category = 'Outros',
    this.favorite = false,
    this.result = '',
    this.options = const [],
    this.criteria = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? newId(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  String title;
  String description;
  String category;
  final DecisionMode mode;
  bool favorite;
  String result;
  List<Alternative> options;
  List<Criterion> criteria;
  final DateTime createdAt;
  DateTime updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'mode': mode.name,
        'favorite': favorite,
        'result': result,
        'options': options.map((o) => o.toJson()).toList(),
        'criteria': criteria.map((c) => c.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Decision.fromJson(Map<String, dynamic> j) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) f) =>
        (j[key] as List? ?? []).map((e) => f(e as Map<String, dynamic>)).toList();
    return Decision(
      id: j['id'] as String,
      title: j['title'] as String,
      description: j['description'] as String? ?? '',
      category: j['category'] as String? ?? 'Outros',
      mode: DecisionMode.values.byName(j['mode'] as String),
      favorite: j['favorite'] as bool? ?? false,
      result: j['result'] as String? ?? '',
      options: list('options', Alternative.fromJson),
      criteria: list('criteria', Criterion.fromJson),
      createdAt: DateTime.parse(j['createdAt'] as String),
      updatedAt: DateTime.parse(j['updatedAt'] as String),
    );
  }

  Decision duplicate() => Decision.fromJson({
        ...toJson(),
        'id': newId(),
        'title': '$title (cópia)',
        'favorite': false,
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
}
