import 'dart:math' as math;
import 'dart:typed_data';
import 'logics.dart';

double cutDistance(Interval x, Interval y) {
  final left = x.a - y.a, right = x.b - y.b;
  return math.sqrt((left * left + right * right) / 2);
}

List<List<Cut>> clusterCuts(List<Cut> cuts, {int? count, double? threshold}) {
  final n = cuts.length;
  if ((count == null) == (threshold == null) ||
      (count != null && (count < 1 || count > n)) ||
      (threshold != null && (!threshold.isFinite || threshold < 0))) {
    throw ArgumentError('Некорректный критерий кластеризации');
  }
  final groups = List.generate(n, (i) => <Cut>[cuts[i]]);
  final active = List.generate(n, (i) => i);
  final distances = List.generate(n, (_) => Float64List(n));
  for (var i = 0; i < n; i++) {
    for (var j = i + 1; j < n; j++) {
      distances[i][j] = distances[j][i] = cutDistance(cuts[i].interval, cuts[j].interval);
    }
  }
  while (active.length > (count ?? 1)) {
    var first = active.first, second = active[1];
    var minimum = distances[first][second];
    for (var i = 0; i < active.length; i++) {
      final a = active[i];
      for (var j = i + 1; j < active.length; j++) {
        final b = active[j];
        if (distances[a][b] < minimum) {
          minimum = distances[a][b];
          first = a;
          second = b;
        }
      }
    }
    if (threshold != null && minimum > threshold) break;
    final m = groups[first].length, k = groups[second].length;
    active.remove(second);
    for (final other in active) {
      if (other == first) continue;
      final average = (m * distances[first][other] + k * distances[second][other]) / (m + k);
      distances[first][other] = distances[other][first] = average;
    }
    groups[first].addAll(groups[second]);
  }
  return [for (final index in active) groups[index]..sort((a, b) => a.value.id.compareTo(b.value.id))];
}
