import 'package:flutter/material.dart';

import '../../core/constants/categories.dart';
import '../../core/services/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common.dart';
import '../comparison/comparison_editor_screen.dart';
import '../history/decision_tile.dart';
import '../random_choice/random_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final recent = AppScope.of(context).decisions.take(3).toList();
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: ListView(padding: const EdgeInsets.all(20), children: [
        Text('Decidi', style: text.titleMedium?.copyWith(color: AppColors.purple)),
        const SizedBox(height: 4),
        Text('O que você precisa decidir hoje?',
            style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 20),
        _Tool(Icons.balance, 'Comparar opções', 'Compare alternativas com seus critérios.',
            AppColors.blue, () => push(context, const ComparisonEditorScreen())),
        _Tool(Icons.casino_outlined, 'Escolha aleatória', 'Deixe a sorte escolher.',
            AppColors.navy, () => push(context, const RandomScreen())),
        const SectionTitle('Categorias'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final c in categories)
            ActionChip(
              avatar: Icon(c.icon, size: 18),
              label: Text(c.name),
              onPressed: () => push(context, ComparisonEditorScreen(category: c.name)),
            ),
        ]),
        if (recent.isNotEmpty) ...[
          const SectionTitle('Decisões recentes'),
          for (final d in recent) DecisionTile(d),
        ],
      ]),
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool(this.icon, this.title, this.subtitle, this.color, this.onTap);
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
        color: color,
        onTap: onTap,
        child: Row(children: [
          Icon(icon, color: Colors.white, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
              Text(subtitle, style: const TextStyle(color: Colors.white)),
            ]),
          ),
          const Icon(Icons.chevron_right, color: Colors.white),
        ]),
      );
}
