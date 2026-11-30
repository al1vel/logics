import 'package:flutter/material.dart' hide Interval;
import 'logics.dart';
import 'fuzzy_operations.dart';

class OperationsScreen extends StatefulWidget {
  const OperationsScreen({super.key, required this.values, required this.initialAlpha});

  final List<LogValue> values;
  final double initialAlpha;

  @override
  State<OperationsScreen> createState() => _OperationsScreenState();
}

class _OperationsScreenState extends State<OperationsScreen> {
  late LogValue x = widget.values.first, y = widget.values[1];
  late double alpha = widget.initialAlpha;
  FuzzyOperation operation = FuzzyOperation.sum;

  Widget operand(String label, LogValue current, ValueChanged<LogValue> update) => SizedBox(
    width: 245,
    child: InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<LogValue>(
          value: current,
          isExpanded: true,
          menuMaxHeight: 350,
          items: [
            for (final value in widget.values)
              DropdownMenuItem(value: value, child: Text('№ ${value.id} · мода ${value.mode.toStringAsFixed(2)}')),
          ],
          onChanged: (v) {
            if (v != null) setState(() => update(v));
          },
        ),
      ),
    ),
  );

  String describe(Interval s) => '[${s.a.toStringAsFixed(3)}; ${s.b.toStringAsFixed(3)}]';

  @override
  Widget build(BuildContext context) {
    final a = x.cut(alpha), b = y.cut(alpha);
    final result = operation == FuzzyOperation.compare ? compareCuts(a, b) : operation.apply(a, b).map(describe).join(' ∪ ');
    return Scaffold(
      appBar: AppBar(title: const Text('Операции с величинами')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Wrap(spacing: 20, runSpacing: 12, children: [operand('Величина X', x, (v) => x = v), operand('Величина Y', y, (v) => y = v)]),
          const SizedBox(height: 24),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final op in FuzzyOperation.values)
                ChoiceChip(label: Text(op.title), selected: operation == op, onSelected: (_) => setState(() => operation = op)),
            ],
          ),
          const SizedBox(height: 20),
          Text('Уровень α = ${alpha.toStringAsFixed(2)}'),
          Slider(value: alpha, divisions: 100, label: alpha.toStringAsFixed(2), onChanged: (v) => setState(() => alpha = v)),
          Text('Срез X   ${describe(a)}'),
          Text('Срез Y   ${describe(b)}'),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${operation.symbol} при α = ${alpha.toStringAsFixed(2)}'),
                  const SizedBox(height: 8),
                  SelectableText(result.isEmpty ? '∅  Пустое множество' : result, style: Theme.of(context).textTheme.headlineSmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
