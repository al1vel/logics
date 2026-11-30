import 'logics.dart';

enum FuzzyOperation {
  sum('Сложение', 'X + Y'),
  difference('Вычитание', 'X − Y'),
  product('Умножение', 'X × Y'),
  quotient('Деление', 'X / Y'),
  union('Объединение', 'X ∪ Y'),
  intersection('Пересечение', 'X ∩ Y'),
  compare('Сравнение', 'X и Y');

  const FuzzyOperation(this.title, this.symbol);

  final String title, symbol;

  List<Interval> apply(Interval x, Interval y) {
    switch (this) {
      case sum:
        return [x + y];
      case difference:
        return [x - y];
      case product:
        return [x * y];
      case quotient:
        return [x / y];
      case union:
      case intersection:
        final (left, right) = x.a <= y.a ? (x, y) : (y, x);
        if (this == union) {
          if (left.precedes(right)) return [left, right];
          return [Interval(left.a, left.b > right.b ? left.b : right.b)];
        }
        if (left.precedes(right)) return [];
        return [Interval(right.a, left.b < right.b ? left.b : right.b)];
      case compare:
        throw StateError('Для сравнения используйте compareCuts');
    }
  }
}

String compareCuts(Interval x, Interval y) {
  if (x.precedes(y)) return 'X строго левее Y';
  if (y.precedes(x)) return 'X строго правее Y';
  if (x.a == y.a && x.b == y.b) return 'Срезы совпадают';
  if (x.b == y.a || y.b == x.a) return 'Срезы касаются';
  return 'Срезы перекрываются';
}
