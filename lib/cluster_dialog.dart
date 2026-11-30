import 'package:flutter/material.dart';
import 'clustering.dart';
import 'logics.dart';

class ClusterDialog extends StatefulWidget {
  const ClusterDialog({super.key, required this.cuts, required this.alpha, required this.plot});

  final List<Cut> cuts;
  final double alpha;
  final Widget Function(List<Cut>) plot;

  @override
  State<ClusterDialog> createState() => _ClusterDialogState();
}

class _ClusterDialogState extends State<ClusterDialog> {
  bool byCount = false;
  final input = TextEditingController(text: '2');
  List<List<Cut>>? groups;
  String? error;

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void calculate() {
    final text = input.text.trim().replaceAll(',', '.');
    final count = int.tryParse(text);
    final threshold = double.tryParse(text);
    setState(() {
      if (byCount && (count == null || count < 1 || count > widget.cuts.length)) {
        error = 'Введите целое число от 1 до ${widget.cuts.length}';
        return;
      }
      if (!byCount && (threshold == null || !threshold.isFinite || threshold < 0)) {
        error = 'Введите конечное число ≥ 0';
        return;
      }
      error = null;
      groups = clusterCuts(widget.cuts, count: byCount ? count : null, threshold: byCount ? null : threshold);
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Кластеризация · α = ${widget.alpha.toStringAsFixed(2)}'),
    content: SizedBox(
      width: 640,
      height: 490,
      child: ListView(
        children: [
          Text(
            'Срезов: ${widget.cuts.length}. Расстояние по границам: √((ΔA² + ΔB²) / 2). Между кластерами берётся среднее попарное расстояние.',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final mode in [false, true])
                ChoiceChip(
                  label: Text(mode ? 'По количеству' : 'По расстоянию'),
                  selected: byCount == mode,
                  onSelected: (_) => setState(() {
                    byCount = mode;
                    groups = null;
                    error = null;
                    input.text = mode ? '3' : '2';
                  }),
                ),
            ],
          ),
          TextField(
            controller: input,
            decoration: InputDecoration(labelText: byCount ? 'Число кластеров' : 'Порог расстояния ε', errorText: error),
            onChanged: (_) => setState(() {
              groups = null;
              error = null;
            }),
            onSubmitted: (_) => calculate(),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(onPressed: calculate, child: const Text('Рассчитать')),
          ),
          if (groups case final result?) ...[
            Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text('Кластеров: ${result.length}')),
            for (final (i, group) in result.indexed)
              ExpansionTile(
                key: ObjectKey(group),
                title: Text('Кластер ${i + 1} · величин: ${group.length}'),
                children: [
                  SizedBox(height: 180, width: double.infinity, child: widget.plot(group)),
                  SelectableText(group.map((r) => '№ ${r.value.id}').join(', ')),
                ],
              ),
          ],
        ],
      ),
    ),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Закрыть'))],
  );
}
