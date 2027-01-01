import 'package:flutter/material.dart';

import '../../core/services/app_state.dart';
import '../../widgets/common.dart';
import 'legal_texts.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _document(BuildContext context, String title, String body) => push(
      context,
      Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Text(body)),
      ));

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil e configurações')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const SectionTitle('Tema'),
        SegmentedButton<ThemeMode>(
          segments: const [
            ButtonSegment(value: ThemeMode.system, label: Text('Sistema')),
            ButtonSegment(value: ThemeMode.light, label: Text('Claro')),
            ButtonSegment(value: ThemeMode.dark, label: Text('Escuro')),
          ],
          selected: {state.themeMode},
          onSelectionChanged: (s) => state.setTheme(s.first),
        ),
        const SectionTitle('Histórico e dados'),
        Text('${state.decisions.length} decisões salvas neste aparelho.'),
        ListTile(
          leading: const Icon(Icons.delete_forever_outlined),
          title: const Text('Apagar todos os meus dados'),
          onTap: () async {
            if (await confirm(context, 'Apagar tudo?',
                'Decisões e configurações serão removidas deste aparelho.')) {
              await state.clearAll();
              if (context.mounted) showMessage(context, 'Dados apagados.');
            }
          },
        ),
        const SectionTitle('Conta'),
        const ListTile(
          leading: Icon(Icons.cloud_off_outlined),
          title: Text('Sincronização: em breve'),
          subtitle: Text('O app funciona sem cadastro.'),
        ),
        const SectionTitle('Sobre'),
        ListTile(
          title: const Text('Política de privacidade'),
          onTap: () => _document(context, 'Privacidade', privacyPolicy),
        ),
        ListTile(
          title: const Text('Termos de uso'),
          onTap: () => _document(context, 'Termos de uso', termsOfUse),
        ),
        const ListTile(
          title: Text('Decidi 1.0.0'),
          subtitle: Text('Menos dúvida, mais decisão.'),
        ),
      ]),
    );
  }
}
