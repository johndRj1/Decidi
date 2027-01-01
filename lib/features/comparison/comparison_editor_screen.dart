import 'package:flutter/material.dart';

import '../../core/constants/categories.dart';
import '../../core/services/app_state.dart';
import '../../core/utils/scoring.dart';
import '../../core/utils/validators.dart';
import '../../models/decision.dart';
import '../../widgets/common.dart';
import 'result_screen.dart';

const _suggestions = [
  'Preço', 'Qualidade', 'Desempenho', 'Durabilidade',
  'Facilidade de uso', 'Localização', 'Tempo', 'Benefícios',
];

const _questions = [
  'O que precisa ser verdade para você ficar satisfeito?',
  'Qual é o seu limite de dinheiro e de tempo?',
  'O que seria um problema inaceitável?',
  'Daqui a um ano, o que ainda vai importar?',
  'Existe uma alternativa que você ainda não considerou?',
];

class ComparisonEditorScreen extends StatefulWidget {
  const ComparisonEditorScreen({super.key, this.decision, this.category});
  final Decision? decision;
  final String? category;

  @override
  State<ComparisonEditorScreen> createState() => _EditorState();
}

class _EditorState extends State<ComparisonEditorScreen> {
  late final Decision _d;
  late final TextEditingController _title;
  late final TextEditingController _description;
  int _step = 0;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    final source = widget.decision;
    // Edita uma cópia: nada muda no histórico até salvar.
    _d = source != null
        ? Decision.fromJson(source.toJson())
        : Decision(
            title: '',
            mode: DecisionMode.comparison,
            category: widget.category ?? 'Outros',
            options: [Alternative(id: newId(), name: ''), Alternative(id: newId(), name: '')],
            criteria: <Criterion>[],
          );
    _title = TextEditingController(text: _d.title);
    _description = TextEditingController(text: _d.description);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _change(VoidCallback f) => setState(() {
        f();
        _dirty = true;
      });

  void _addCriterion(String name) => _change(
      () => _d.criteria = [..._d.criteria, Criterion(id: newId(), name: name)]);

  Future<void> _next() async {
    if (_step == 0) {
      final error = validateComparison(
          _title.text, _d.options.map((o) => o.name).toList(), const ['ok']);
      if (error != null) return showMessage(context, error);
    } else if (_step == 1) {
      final error = validateComparison(_title.text, _d.options.map((o) => o.name).toList(),
          _d.criteria.map((c) => c.name).toList());
      if (error != null) return showMessage(context, error);
    } else {
      return _finish();
    }
    setState(() => _step++);
  }

  Future<void> _finish() async {
    final missing =
        _d.options.any((o) => _d.criteria.any((c) => !o.scores.containsKey(c.id)));
    if (missing) return showMessage(context, 'Dê todas as notas antes de ver o resultado.');
    _d.title = _title.text.trim();
    _d.description = _description.text.trim();
    final best = winners(rank(_d.options, _d.criteria));
    _d.result = best.length > 1
        ? 'Empate: ${best.map((r) => r.option.name).join(' e ')}'
        : best.first.option.name;
    try {
      await AppScope.read(context).save(_d);
    } catch (_) {
      if (mounted) showMessage(context, 'Não foi possível salvar. Tente novamente.');
      return;
    }
    if (!mounted) return;
    setState(() => _dirty = false);
    await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => ResultScreen(decision: _d)));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 0 && !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (_step > 0) {
          setState(() => _step--);
          return;
        }
        final leave = await confirm(context, 'Descartar alterações?',
            'O que você preencheu será perdido.', action: 'Descartar');
        if (leave && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(const ['1. A decisão', '2. Critérios', '3. Notas'][_step]),
          actions: [
            IconButton(
              tooltip: 'Perguntas para ajudar',
              icon: const Icon(Icons.help_outline),
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (_) => ListView(shrinkWrap: true, children: [
                  for (final q in _questions)
                    ListTile(leading: const Icon(Icons.lightbulb_outline), title: Text(q)),
                ]),
              ),
            ),
          ],
        ),
        body: ListView(
          key: ValueKey(_step),
          padding: const EdgeInsets.all(20),
          children: switch (_step) { 0 => _basics(), 1 => _criteria(), _ => _scores() },
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: FilledButton(
                onPressed: _next, child: Text(_step == 2 ? 'Ver resultado' : 'Continuar')),
          ),
        ),
      ),
    );
  }

  List<Widget> _basics() => [
        TextField(
          controller: _title,
          maxLength: 80,
          onChanged: (_) => _change(() {}),
          decoration: const InputDecoration(labelText: 'Título da decisão'),
        ),
        TextField(
          controller: _description,
          maxLength: 500,
          maxLines: 3,
          minLines: 1,
          onChanged: (_) => _change(() {}),
          decoration: const InputDecoration(labelText: 'Descrição (opcional)'),
        ),
        const SectionTitle('Categoria'),
        Wrap(spacing: 8, runSpacing: 4, children: [
          for (final c in categories)
            ChoiceChip(
              label: Text(c.name),
              selected: _d.category == c.name,
              onSelected: (_) => _change(() => _d.category = c.name),
            ),
        ]),
        const SectionTitle('Alternativas'),
        for (final (i, o) in _d.options.indexed)
          Padding(
            key: ValueKey(o.id),
            padding: const EdgeInsets.only(bottom: 10),
            child: TextFormField(
              initialValue: o.name,
              maxLength: 60,
              onChanged: (v) => _change(() => o.name = v),
              decoration: InputDecoration(
                labelText: 'Alternativa ${i + 1}',
                counterText: '',
                suffixIcon: _d.options.length > 2
                    ? IconButton(
                        tooltip: 'Remover',
                        icon: const Icon(Icons.close),
                        onPressed: () => _change(() =>
                            _d.options = _d.options.where((x) => x.id != o.id).toList()),
                      )
                    : null,
              ),
            ),
          ),
        TextButton.icon(
          onPressed: () => _change(
              () => _d.options = [..._d.options, Alternative(id: newId(), name: '')]),
          icon: const Icon(Icons.add),
          label: const Text('Adicionar alternativa'),
        ),
      ];

  List<Widget> _criteria() => [
        const Text('O que pesa na escolha? Dê a cada critério uma importância de 1 a 5.'),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 4, children: [
          for (final s in _suggestions)
            if (!_d.criteria.any((c) => c.name.toLowerCase() == s.toLowerCase()))
              ActionChip(label: Text('+ $s'), onPressed: () => _addCriterion(s)),
          ActionChip(label: const Text('+ Outro'), onPressed: () => _addCriterion('')),
        ]),
        const SizedBox(height: 12),
        for (final c in _d.criteria)
          AppCard(
            key: ValueKey(c.id),
            child: Column(children: [
              TextFormField(
                initialValue: c.name,
                maxLength: 40,
                onChanged: (v) => _change(() => c.name = v),
                decoration: InputDecoration(
                  labelText: 'Critério',
                  counterText: '',
                  suffixIcon: IconButton(
                    tooltip: 'Remover',
                    icon: const Icon(Icons.close),
                    onPressed: () => _change(
                        () => _d.criteria = _d.criteria.where((x) => x.id != c.id).toList()),
                  ),
                ),
              ),
              Row(children: [
                Text('Importância ${c.weight}/5'),
                Expanded(
                  child: Slider(
                    value: c.weight.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    label: '${c.weight}',
                    onChanged: (v) => _change(() => c.weight = v.round()),
                  ),
                ),
              ]),
            ]),
          ),
      ];

  List<Widget> _scores() => [
        const Text('Notas de 0 a 10. Nota alta é sempre boa: em "Preço", 10 = mais vantajoso.'),
        const SizedBox(height: 12),
        for (final o in _d.options)
          AppCard(
            key: ValueKey(o.id),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(o.name, style: Theme.of(context).textTheme.titleLarge),
              for (final c in _d.criteria) ...[
                const SizedBox(height: 8),
                Text('${c.name}: ${o.scores[c.id]?.round() ?? 'sem nota'}'),
                Slider(
                  value: o.scores[c.id] ?? 0,
                  max: 10,
                  divisions: 10,
                  label: '${(o.scores[c.id] ?? 0).round()}',
                  onChanged: (v) => _change(() => o.scores[c.id] = v),
                  onChangeStart: (v) => _change(() => o.scores[c.id] = v),
                ),
              ],
              TextFormField(
                initialValue: o.notes,
                maxLength: 300,
                minLines: 1,
                maxLines: 3,
                onChanged: (v) => _change(() => o.notes = v),
                decoration: const InputDecoration(labelText: 'Observações (opcional)'),
              ),
            ]),
          ),
      ];
}
