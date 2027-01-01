import 'package:flutter/material.dart';

import '../../models/decision.dart';
import '../../repositories/decision_repository.dart';

class AppState extends ChangeNotifier {
  AppState(this.repository);
  final DecisionRepository repository;

  List<Decision> decisions = [];
  ThemeMode themeMode = ThemeMode.system;

  Future<void> load() async {
    decisions = await repository.all();
    final theme = await repository.getSetting('theme');
    themeMode = ThemeMode.values.asNameMap()[theme] ?? ThemeMode.system;
    notifyListeners();
  }

  Future<void> save(Decision d) async {
    d.updatedAt = DateTime.now();
    await repository.save(d);
    await _refresh();
  }

  Future<void> delete(String id) async {
    await repository.delete(id);
    await _refresh();
  }

  Future<void> clearAll() async {
    await repository.clear();
    await load();
  }

  Future<void> setTheme(ThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
    await repository.setSetting('theme', mode.name);
  }

  Future<void> _refresh() async {
    decisions = await repository.all();
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Para usar em initState e callbacks, sem inscrever o widget.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
