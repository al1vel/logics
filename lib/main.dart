import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'logics.dart';
import 'export.dart';
import 'operations_screen.dart';
import 'cluster_dialog.dart';

void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Логнормальные величины',
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    home: const Lab(),
  ),
);

class Lab extends StatefulWidget {
  const Lab({super.key});
  @override
  State<Lab> createState() => _LabState();
}

class _LabState extends State<Lab> {
  final random = math.Random();
  int count = 100, stage = 0;
  int? focus;
  double alpha = .2, beta = .5;
  late List<LogValue> values = generate(count, random);
  final journal = <String>[];
  List<Cut> rows() => evaluate(values, alpha);
  void record() {
    final time = DateTime.now().toIso8601String();
    for (final r in rows()) {
      final v = r.value, s = r.interval;
      journal.add(
        [
          time,
          v.id,
          v.mu,
          v.sigma,
          v.mode,
          alpha,
          beta,
          s.a,
          s.b,
          s.length,
          s.middle,
          s.score,
          r.normalized,
          r.normalized >= beta,
        ].join(';'),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    record();
  }

  Future<void> export() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final path = await saveLog(
        [
          'time;id;mu;sigma;mode;alpha;alpha2;A;B;l;m;p;p_norm;selected',
          ...journal,
        ].join('\n'),
      );
      messenger.showSnackBar(
        SnackBar(content: Text('Журнал сохранён · $path')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Ошибка записи · $e')));
    }
  }

  Widget slider(String label, double value, ValueChanged<double> change) => Row(
    children: [
      SizedBox(width: 135, child: Text('$label  ${value.toStringAsFixed(2)}')),
      Expanded(
        child: Slider(
          value: value,
          divisions: 100,
          onChanged: (x) => setState(() => change(x)),
          onChangeEnd: (_) => record(),
        ),
      ),
    ],
  );
  @override
  Widget build(BuildContext context) {
    final all = rows();
    final shown = stage == 2
        ? all.where((r) => r.normalized >= beta).toList()
        : all;
    final selected = shown.any((r) => r.value.id == focus) ? focus : null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Логнормальные величины'),
        actions: [
          IconButton(
            tooltip: 'Операции с величинами',
            icon: const Icon(Icons.calculate_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    OperationsScreen(values: values, initialAlpha: alpha),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Сохранить журнал CSV',
            onPressed: export,
            icon: const Icon(Icons.download),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Размер набора'),
              DropdownButton<int>(
                value: count,
                items: [100, 150, 200, 250, 300]
                    .map((n) => DropdownMenuItem(value: n, child: Text('$n')))
                    .toList(),
                onChanged: (n) => setState(() => count = n!),
              ),
              FilledButton(
                onPressed: () => setState(() {
                  values = generate(count, random);
                  focus = null;
                  record();
                }),
                child: const Text('Сгенерировать'),
              ),
            ],
          ),
          slider('Уровень α', alpha, (x) => alpha = x),
          slider('Порог α₂', beta, (x) => beta = x),
          Wrap(
            spacing: 8,
            children: [
              for (final (i, title) in [
                'Исходные',
                'α-срезы',
                'После отбора',
              ].indexed)
                ChoiceChip(
                  label: Text(title),
                  selected: stage == i,
                  onSelected: (_) => setState(() => stage = i),
                ),
            ],
          ),
          if (stage == 1)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.scatter_plot_outlined),
                  label: const Text('Кластеризация'),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => ClusterDialog(
                      cuts: all,
                      alpha: alpha,
                      plot: (group) =>
                          CustomPaint(painter: Plot(group, alpha, null)),
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text('Величин: ${shown.length} из ${all.length}'),
          ),
          SizedBox(
            height: 230,
            child: CustomPaint(
              painter: Plot(shown, stage == 0 ? 0 : alpha, selected),
            ),
          ),
          if (shown.isEmpty)
            const Text('При выбранном пороге ни одна шапочка не прошла отбор.'),
          for (final r in shown)
            ListTile(
              selected: selected == r.value.id,
              onTap: () => setState(
                () => focus = focus == r.value.id ? null : r.value.id,
              ),
              leading: Icon(
                Icons.circle,
                size: 14,
                color: curveColor(r.value.id),
              ),
              title: Text(
                '№ ${r.value.id}   μ = ${r.value.mu.toStringAsFixed(3)}   σ = ${r.value.sigma.toStringAsFixed(3)}   Мода = ${r.value.mode.toStringAsFixed(2)}',
              ),
              subtitle: stage == 0
                  ? null
                  : Text(
                      'A = ${r.interval.a.toStringAsFixed(2)}   B = ${r.interval.b.toStringAsFixed(2)}   l = ${r.interval.length.toStringAsFixed(2)}   m = ${r.interval.middle.toStringAsFixed(2)}   p = ${r.interval.score.toStringAsFixed(2)}   p/max = ${r.normalized.toStringAsFixed(4)}',
                    ),
            ),
        ],
      ),
    );
  }
}

Color curveColor(int id) =>
    HSVColor.fromAHSV(1, (id * 137.5) % 360, .75, .66).toColor();

class Plot extends CustomPainter {
  final List<Cut> rows;
  final double level;
  final int? focus;
  Plot(this.rows, this.level, this.focus);
  @override
  void paint(Canvas canvas, Size size) {
    Offset point(num x, double y) => Offset(
      36 + (size.width - 50) * x / 110,
      12 + (size.height - 38) * (1 - y),
    );
    void label(String s, Offset pos) {
      final t =
          TextPainter(
              text: TextSpan(
                text: s,
                style: const TextStyle(color: Colors.black87, fontSize: 11),
              ),
            )
            ..textDirection = TextDirection.ltr
            ..layout();
      t.paint(canvas, pos);
      t.dispose();
    }

    for (final y in [0.0, .25, .5, .75, 1.0]) {
      canvas.drawLine(
        point(0, y),
        point(110, y),
        Paint()..color = Colors.black12,
      );
      label(y.toStringAsFixed(2), point(0, y) - const Offset(34, 7));
    }
    for (final x in [0, 25, 50, 75, 100]) {
      label('$x', point(x, 0) + const Offset(0, 4));
    }
    label('x', point(110, 0));
    for (final r in [
      ...rows.where((r) => r.value.id != focus),
      ...rows.where((r) => r.value.id == focus),
    ]) {
      final v = r.value;
      final paint = Paint()
        ..color = curveColor(v.id).withValues(
          alpha: focus == null
              ? 0.48
              : focus == v.id
              ? 1
              : .12,
        )
        ..strokeWidth = focus == v.id ? 4.5 : 2.6
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round;
      final bounds = level == 0 ? v.cut(0) : r.interval;
      if (bounds.length == 0) {
        canvas.drawCircle(point(v.mode, 1), paint.strokeWidth / 2, paint);
        continue;
      }
      // Parameterize both axes by z so the peak and both endpoints are sampled exactly.
      final radius = math.log(bounds.b / v.mode) / v.sigma;
      final path = Path();
      Offset position(double z) =>
          point(v.mode * math.exp(v.sigma * z), math.exp(-z * z / 2));
      Offset tangent(double z) => Offset(
        (size.width - 50) / 110 * v.sigma * v.mode * math.exp(v.sigma * z),
        (size.height - 38) * z * math.exp(-z * z / 2),
      );
      final start = position(-radius);
      path.moveTo(start.dx, start.dy);
      const segments = 32;
      final step = 2 * radius / segments;
      for (var i = 0; i < segments; i++) {
        final left = -radius + i * step, right = -radius + (i + 1) * step;
        final end = position(right);
        final c1 = position(left) + tangent(left) * (step / 3);
        final c2 = end - tangent(right) * (step / 3);
        path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
      }
      canvas.drawPath(path, paint..style = PaintingStyle.stroke);
    }
    if (level > 0) {
      canvas.drawLine(
        point(0, level),
        point(110, level),
        Paint()..color = Colors.black54,
      );
    }
  }

  @override
  bool shouldRepaint(Plot old) => true;
}
