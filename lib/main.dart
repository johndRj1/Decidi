import 'package:flutter/material.dart';

import 'app.dart';
import 'core/services/app_state.dart';
import 'repositories/decision_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState(SqliteDecisionRepository());
  await state.load();
  runApp(DecidiApp(state: state));
}
