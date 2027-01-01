import 'package:flutter/material.dart';

import '../../core/constants/categories.dart';
import '../../core/services/app_state.dart';
import '../../models/decision.dart';
import '../../widgets/common.dart';
import '../comparison/result_screen.dart';
import '../random_choice/random_screen.dart';

String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

class DecisionTile extends StatelessWidget {
  const DecisionTile(this.decision, {super.key});
  final Decision decision;

  void _open(BuildContext context) => push(
      context,
      switch (decision.mode) {
        DecisionMode.comparison => ResultScreen(decision: decision),
        DecisionMode.random => RandomScreen(decision: decision),
      });

  Future<void> _action(BuildContext context, String action) async {
    final state = AppScope.read(context);
    try {
      switch (action) {
        case 'rename':
          var title = decision.title;
          final ok = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Renomear'),
              content: TextFormField(
                  initialValue: title, maxLength: 80, onChanged: (v) => title = v),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancelar')),
                FilledButton(
                    onPressed: () => Navigator.pop(context, true), child: const Text('Salvar')),
              ],
            ),
          );
          if (ok == true && title.trim().isNotEmpty) {
            decision.title = title.trim();
            await state.save(decision);
          }
        case 'duplicate':
          await state.save(decision.duplicate());
        case 'delete':
          if (await confirm(context, 'Excluir decisão?', 'Essa ação não pode ser desfeita.')) {
            await state.delete(decision.id);
          }
      }
    } catch (_) {
      if (context.mounted) showMessage(context, 'Não foi possível concluir a ação.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return AppCard(
      onTap: () => _open(context),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(categoryIcon(decision.category), color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(decision.title, style: Theme.of(context).textTheme.titleMedium),
            Text('${formatDate(decision.createdAt)} · ${decision.category} · ${decision.mode.label}',
                style: Theme.of(context).textTheme.bodySmall),
            if (decision.options.isNotEmpty)
              Text(decision.options.map((o) => o.name).join(', '),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            if (decision.result.isNotEmpty)
              Text('Resultado: ${decision.result}',
                  maxLines: 2, overflow: TextOverflow.ellipsis),
          ]),
        ),
        Column(children: [
          IconButton(
            tooltip: decision.favorite ? 'Remover dos favoritos' : 'Favoritar',
            icon: Icon(decision.favorite ? Icons.star : Icons.star_border),
            onPressed: () {
              decision.favorite = !decision.favorite;
              state.save(decision);
            },
          ),
          PopupMenuButton<String>(
            tooltip: 'Mais ações',
            onSelected: (v) => _action(context, v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'rename', child: Text('Renomear')),
              PopupMenuItem(value: 'duplicate', child: Text('Duplicar')),
              PopupMenuItem(value: 'delete', child: Text('Excluir')),
            ],
          ),
        ]),
      ]),
    );
  }
}
