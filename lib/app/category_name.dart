import '../core/l10n/app_localizations.dart';
import '../domain/models.dart';

/// The name typed by the user, or the translation of a built-in category.
String categoryName(TxnCategory c, AppLocalizations l) =>
    c.name ??
    switch (c.nameKey) {
      'groceries' => l.categoryGroceries,
      'dining' => l.categoryDining,
      'transport' => l.categoryTransport,
      'housing' => l.categoryHousing,
      'bills' => l.categoryBills,
      'health' => l.categoryHealth,
      'shopping' => l.categoryShopping,
      'education' => l.categoryEducation,
      'fun' => l.categoryFun,
      'family' => l.categoryFamily,
      'subscriptions' => l.categorySubscriptions,
      'other' => l.categoryOther,
      'salary' => l.categorySalary,
      'freelance' => l.categoryFreelance,
      'giftIncome' => l.categoryGiftIncome,
      'refund' => l.categoryRefund,
      'otherIncome' => l.categoryOtherIncome,
      final key => throw StateError('No translation for category $key'),
    };
