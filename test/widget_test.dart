import 'package:decidi/app.dart';
import 'package:decidi/core/services/app_state.dart';
import 'package:decidi/repositories/decision_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final size in const [Size(320, 568), Size(412, 915), Size(800, 1280)]) {
    testWidgets('navega pelas quatro áreas em $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final state = AppState(MemoryDecisionRepository());
      await state.load();
      await tester.pumpWidget(DecidiApp(state: state));
      await tester.pumpAndSettle();
      expect(find.text('O que você precisa decidir hoje?'), findsOneWidget);
      for (final tab in ['Comparar', 'Histórico', 'Perfil']) {
        await tester.tap(find.widgetWithText(NavigationDestination, tab));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
