import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/domain/models.dart';

final _createdAt = DateTime.utc(2026, 12, 25, 9);

Txn _txn({String? note = 'قهوة', String? categoryId = 'food'}) => Txn(
  id: 't',
  type: TxnType.expense,
  amount: 4500,
  walletId: 'cash',
  categoryId: categoryId,
  date: LocalDate(2026, 12, 25),
  note: note,
  createdAt: _createdAt,
  updatedAt: _createdAt,
);

void main() {
  test('models are equal by value', () {
    expect(_txn(), _txn());
    expect(_txn().hashCode, _txn().hashCode);
    expect(_txn(), isNot(_txn(note: 'شاي')));
    expect(_txn(), isNot(_txn(categoryId: 'car')));
  });

  test('copyWith changes only what is given', () {
    final copy = _txn().copyWith(amount: 5000);
    expect(copy.amount, 5000);
    expect(copy.copyWith(amount: 4500), _txn());
  });

  test('copyWith can clear an optional field', () {
    expect(_txn().copyWith(note: () => null), _txn(note: null));

    const seeded = TxnCategory(
      id: 'c',
      nameKey: 'dining',
      type: CategoryType.expense,
      icon: 'food',
      color: CategoryColor.aqua,
      sortOrder: 0,
    );
    final renamed = seeded.copyWith(nameKey: () => null, name: () => 'أكل');
    expect((renamed.nameKey, renamed.name), (null, 'أكل'));
    expect(renamed.icon, 'food');
  });

  test('settings start without a currency, following the system', () {
    const settings = AppSettings();
    expect(settings.currencyCode, isNull);
    expect(settings.language, isNull);
    expect(settings.theme, AppThemeMode.system);
    expect(settings.weekStart, WeekStart.saturday);
    expect(settings.lockEnabled, isFalse);
  });
}
