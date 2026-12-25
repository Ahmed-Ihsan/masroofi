import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/features/txn_form/txn_form_controller.dart';

void main() {
  TxnCategory category(String id, {bool archived = false}) => TxnCategory(
    id: id,
    name: id,
    type: CategoryType.expense,
    icon: 'dots',
    color: CategoryColor.gray,
    sortOrder: 0,
    archived: archived,
  );
  final [a, b, c, d] = ['a', 'b', 'c', 'd'].map(category).toList();
  final all = [a, b, c, d];

  test('orders by use, then as the user ordered them', () {
    expect(mostUsedCategories(all, {'c': 5, 'd': 1}, limit: 3), [c, d, a]);
  });

  test('leaves out archived ones, unless they must be shown', () {
    final old = category('old', archived: true);
    final use = {'old': 9};
    expect(mostUsedCategories([old, a, b], use, limit: 2), [a, b]);
    expect(mostUsedCategories([old, a, b], use, limit: 2, mustShow: [old]), [
      a,
      old,
    ]);
  });

  test('adds one that must be shown when there is room', () {
    final old = category('old', archived: true);
    expect(mostUsedCategories([a, old], {}, mustShow: [old]), [a, old]);
  });

  test('never drops one that must be shown for another', () {
    // c is the last of the three, and d is not among them.
    expect(mostUsedCategories(all, {}, limit: 3, mustShow: [c, d]), [a, c, d]);
  });
}
