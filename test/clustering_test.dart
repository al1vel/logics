import 'package:flutter_test/flutter_test.dart';
import 'package:logics/clustering.dart';
import 'package:logics/logics.dart';

void main() {
  final cuts = [
    for (final x in [1, 3, 8, 16])
      (
        value: LogValue(x, x.toDouble(), .2),
        interval: Interval(x.toDouble(), x.toDouble()),
        normalized: 0.0,
      ),
  ];
  test('Метрика учитывает обе границы', () {
    expect(
      cutDistance(Interval(1, 4), Interval(1, 6)),
      closeTo(1.41421356, 1e-7),
    );
  });
  test('Средняя связь, включительный порог и заданное число групп', () {
    expect(clusterCuts(cuts, threshold: 5.9).map((g) => g.length), [2, 1, 1]);
    expect(clusterCuts(cuts, threshold: 6).map((g) => g.length), [3, 1]);
    expect(clusterCuts(cuts, count: 2).map((g) => g.length), [3, 1]);
    expect(clusterCuts(cuts, count: 1).single.length, 4);
    expect(clusterCuts(cuts, threshold: 0).length, 4);
  });
}
