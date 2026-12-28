import 'package:intl/intl.dart';

class Money implements Comparable<Money> {
  const Money(this.paise);
  factory Money.rupees(num rupees) => Money((rupees * 100).round());
  static const zero = Money(0);
  final int paise;

  Money operator +(Money o) => Money(paise + o.paise);
  Money operator -(Money o) => Money(paise - o.paise);
  Money operator *(int q) => Money(paise * q);
  bool operator >=(Money o) => paise >= o.paise;
  bool operator <(Money o) => paise < o.paise;
  bool operator <=(Money o) => paise <= o.paise;
  bool operator >(Money o) => paise > o.paise;

  @override
  int compareTo(Money o) => paise.compareTo(o.paise);
  @override
  bool operator ==(Object other) => other is Money && other.paise == paise;
  @override
  int get hashCode => paise.hashCode;

  String format() => NumberFormat.currency(
        locale: 'en_IN',
        symbol: '₹',
        decimalDigits: paise % 100 == 0 ? 0 : 2,
      ).format(paise / 100);
}
