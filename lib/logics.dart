import 'dart:math' as math;

class Interval {
  final double a, b;
  Interval(this.a, this.b) {
    if (!a.isFinite || !b.isFinite || a > b)
      throw ArgumentError('Некорректный интервал');
  }
  double get length => b - a;
  double get middle => (a + b) / 2;
  double get score => length * middle;
  Interval operator +(Interval v) => Interval(a + v.a, b + v.b);
  Interval operator -(Interval v) => Interval(a - v.b, b - v.a);
  Interval operator *(Interval v) {
    final ends = [a * v.a, a * v.b, b * v.a, b * v.b];
    return Interval(ends.reduce(math.min), ends.reduce(math.max));
  }

  Interval operator /(Interval v) {
    if (v.a <= 0 && v.b >= 0) throw ArgumentError('Делитель содержит ноль');
    return this * Interval(1 / v.b, 1 / v.a);
  }

  bool precedes(Interval v) => b < v.a;
}

class LogValue {
  final int id;
  final double mode, sigma;
  LogValue(this.id, this.mode, this.sigma);

  double get mu => math.log(mode) + sigma * sigma;
  double membership(double x) {
    if (x <= 0) return 0;
    final z = math.log(x / mode) / sigma;
    return math.exp(-0.5 * z * z);
  }

  Interval cut(double alpha) {
    final radius = alpha == 0
        ? 4.0
        : math.min(4.0, math.sqrt(-2 * math.log(alpha)));
    return Interval(
      mode * math.exp(-sigma * radius),
      mode * math.exp(sigma * radius),
    );
  }
}

List<LogValue> generate(int n, math.Random random) => List.generate(
  n,
  (i) => LogValue(
    i + 1,
    8 + 38 * random.nextDouble(),
    .13 + .085 * random.nextDouble(),
  ),
);

typedef Cut = ({LogValue value, Interval interval, double normalized});
List<Cut> evaluate(List<LogValue> values, double alpha) {
  final intervals = values.map((v) => v.cut(alpha)).toList();
  final maximum = intervals.fold(0.0, (m, v) => math.max(m, v.score));
  return [
    for (int i = 0; i < values.length; i++)
      (
        value: values[i],
        interval: intervals[i],
        normalized: maximum == 0 ? 0.0 : intervals[i].score / maximum,
      ),
  ];
}
