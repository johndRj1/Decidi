import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/services/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/randomizer.dart';
import '../../core/utils/validators.dart';
import '../../models/decision.dart';
import '../../widgets/common.dart';

enum DrawKind {
  wheel('Roleta'),
  names('Nomes'),
  numbers('Números'),
  two('Entre duas'),
  elimination('Eliminação');

  const DrawKind(this.label);
  final String label;
}

class RandomScreen extends StatefulWidget {
  const RandomScreen({super.key, this.decision});
  final Decision? decision;

  @override
  State<RandomScreen> createState() => _RandomState();
}

class _RandomState extends State<RandomScreen> {
  final _random = Randomizer();
  late final TextEditingController _options;
  final _count = TextEditingController(text: '1');
  final _min = TextEditingController(text: '1');
  final _max = TextEditingController(text: '100');
  DrawKind _kind = DrawKind.wheel;
  double _turns = 0;
  bool _spinning = false;
  String _result = '';
  List<String> _wheel = [];
  List<String>? _remaining; // eliminação em andamento

  @override
  void initState() {
    super.initState();
    _options = TextEditingController(
        text: widget.decision?.options.map((o) => o.name).join('\n') ?? '');
    _wheel = parseOptions(_options.text);
  }

  @override
  void dispose() {
    for (final c in [_options, _count, _min, _max]) {
      c.dispose();
    }
    super.dispose();
  }

  void _reset() => setState(() {
        _wheel = parseOptions(_options.text);
        _remaining = null;
        _result = '';
      });

  Future<void> _record(String result, List<String> names) async {
    try {
      await AppScope.read(context).save(Decision(
        title: 'Sorteio: ${_kind.label}',
        mode: DecisionMode.random,
        result: result,
        options: names.map((n) => Alternative(id: newId(), name: n)).toList(),
      ));
    } catch (_) {
      if (mounted) showMessage(context, 'Não foi possível salvar no histórico.');
    }
  }

  void _draw() {
    if (_spinning) return;
    FocusScope.of(context).unfocus();
    final names = parseOptions(_options.text);
    try {
      if (_kind == DrawKind.numbers) {
        final min = int.tryParse(_min.text), max = int.tryParse(_max.text);
        final count = int.tryParse(_count.text);
        if (min == null || max == null || count == null) {
          return showMessage(context, 'Preencha com números inteiros.');
        }
        final result = _random.numbers(min, max, count).join(', ');
        setState(() => _result = result);
        _record(result, ['$min a $max']);
        return;
      }
      if (_kind == DrawKind.two && names.length != 2) {
        return showMessage(context, 'Escreva exatamente duas alternativas.');
      }
      if (names.length < 2) return showMessage(context, 'Escreva pelo menos duas opções.');
      switch (_kind) {
        case DrawKind.wheel:
          final i = _random.index(names.length);
          // Leva o centro da fatia i até o ponteiro, no topo, após 5 voltas.
          final target = 1 - (i + 0.5) / names.length;
          setState(() {
            _wheel = names;
            _spinning = true;
            _result = '';
            _turns = _turns.floorToDouble() + 5 + target;
          });
          _pending = (names[i], names);
        case DrawKind.names:
          final result = _random.sample(names, int.tryParse(_count.text) ?? 0).join(', ');
          setState(() => _result = result);
          _record(result, names);
        case DrawKind.two:
          final result = _random.pick(names);
          setState(() => _result = result);
          _record(result, names);
        case DrawKind.elimination:
          final left = List<String>.of(_remaining ?? names);
          final out = left.removeAt(_random.index(left.length));
          setState(() {
            _remaining = left.length > 1 ? left : null;
            _result = left.length > 1
                ? 'Saiu: $out\nRestam: ${left.join(', ')}'
                : 'Vencedor: ${left.single}';
          });
          if (left.length == 1) _record(left.single, names);
        case DrawKind.numbers:
          break;
      }
    } on ArgumentError catch (e) {
      showMessage(context, '${e.message}');
    }
  }

  (String, List<String>)? _pending;

  void _onSpinEnd() {
    final pending = _pending;
    if (pending == null) return;
    _pending = null;
    setState(() {
      _spinning = false;
      _result = pending.$1;
    });
    _record(pending.$1, pending.$2);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Escolha aleatória')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Wrap(spacing: 8, children: [
          for (final k in DrawKind.values)
            ChoiceChip(
              label: Text(k.label),
              selected: _kind == k,
              onSelected: _spinning
                  ? null
                  : (_) {
                      _kind = k;
                      _reset();
                    },
            ),
        ]),
        const SizedBox(height: 16),
        if (_kind == DrawKind.numbers)
          Row(children: [
            Expanded(child: _number(_min, 'Mínimo')),
            const SizedBox(width: 8),
            Expanded(child: _number(_max, 'Máximo')),
          ])
        else
          TextField(
            controller: _options,
            enabled: !_spinning,
            minLines: 4,
            maxLines: 10,
            onChanged: (_) => _reset(),
            decoration: const InputDecoration(
                labelText: 'Uma opção por linha', hintText: 'Pizza\nHambúrguer\nSushi'),
          ),
        if (_kind == DrawKind.numbers || _kind == DrawKind.names) ...[
          const SizedBox(height: 8),
          _number(_count, 'Quantos sortear'),
        ],
        const SizedBox(height: 16),
        if (_kind == DrawKind.wheel && _wheel.length >= 2)
          Center(
            child: Column(children: [
              const Icon(Icons.arrow_drop_down, size: 40),
              AnimatedRotation(
                turns: _turns,
                duration: const Duration(seconds: 3),
                curve: Curves.easeOutCubic,
                onEnd: _onSpinEnd,
                child: CustomPaint(
                    size: const Size.square(240), painter: _WheelPainter(_wheel)),
              ),
              const SizedBox(height: 16),
            ]),
          ),
        FilledButton.icon(
          onPressed: _spinning ? null : _draw,
          icon: const Icon(Icons.casino_outlined),
          label: Text(_kind == DrawKind.elimination && _remaining != null
              ? 'Eliminar próxima'
              : 'Sortear'),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _result.isEmpty
              ? const SizedBox.shrink()
              : Padding(
                  key: ValueKey(_result),
                  padding: const EdgeInsets.only(top: 20),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(_result,
                        textAlign: TextAlign.center, style: text.headlineSmall),
                  ),
                ),
        ),
      ]),
    );
  }

  Widget _number(TextEditingController c, String label) => TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(signed: true),
        decoration: InputDecoration(labelText: label),
      );
}

class _WheelPainter extends CustomPainter {
  _WheelPainter(this.names);
  final List<String> names;

  @override
  void paint(Canvas canvas, Size size) {
    const colors = [AppColors.blue, AppColors.purple, AppColors.navy];
    final radius = size.width / 2;
    final center = Offset(radius, radius);
    final sweep = 2 * pi / names.length;
    for (var i = 0; i < names.length; i++) {
      final start = -pi / 2 + i * sweep;
      // Evita duas fatias vizinhas da mesma cor no fechamento da roda.
      final color = (i == names.length - 1 && i % 3 == 0) ? colors[1] : colors[i % 3];
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), start, sweep, true,
          Paint()..color = color);
      if (names.length > 16) continue; // rótulos ficariam ilegíveis
      final label = TextPainter(
        text: TextSpan(
            text: names[i], style: const TextStyle(color: Colors.white, fontSize: 12)),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: radius * 0.6);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(start + sweep / 2);
      label.paint(canvas, Offset(radius * 0.3, -label.height / 2));
      canvas.restore();
      label.dispose();
    }
  }

  @override
  bool shouldRepaint(_WheelPainter old) => old.names.join('\n') != names.join('\n');
}
