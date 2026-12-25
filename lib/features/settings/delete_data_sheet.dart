import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/context.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/report_error.dart';
import '../../core/text_normalize.dart';
import '../../core/theme/app_theme.dart';
import '../../data/app_data_repository.dart';
import '../../ui/app_button.dart';
import '../../ui/app_sheet.dart';
import '../../ui/app_text_field.dart';
import '../../ui/error_note.dart';

/// Deletes everything the user has saved, once a word is typed to confirm.
Future<void> showDeleteDataSheet(BuildContext context) => showAppSheet<void>(
  context,
  title: context.l10n.deleteAllTitle,
  builder: (_) => const _DeleteData(),
);

class _DeleteData extends ConsumerStatefulWidget {
  const _DeleteData();

  @override
  ConsumerState<_DeleteData> createState() => _DeleteDataState();
}

class _DeleteDataState extends ConsumerState<_DeleteData> {
  final _word = TextEditingController();
  bool _isDeleting = false;
  bool _hasFailed = false;

  @override
  void dispose() {
    _word.dispose();
    super.dispose();
  }

  /// The router goes to the welcome page once the currency is gone, and takes
  /// this sheet with it.
  Future<void> _delete() async {
    // A second tap can come before the button is disabled.
    if (_isDeleting) return;
    setState(() {
      _isDeleting = true;
      _hasFailed = false;
    });
    try {
      await ref.read(appDataRepositoryProvider).deleteAll();
    } catch (error, stack) {
      reportError(error, stack, 'while deleting all data');
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
        _hasFailed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final counts = ref.watch(dataCountsProvider);
    final isConfirmed =
        normalizeForSearch(_word.text) == normalizeForSearch(l.deleteWord);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18,
      children: [
        Text(
          // Empty for the moment it takes to count.
          counts.isLoading ? '' : _whatIsDeleted(counts.value, l),
          style: appText(16, 27, FontWeight.w400, context.tokens.ink2),
        ),
        AppTextField(
          label: l.deleteWordLabel(l.deleteWord),
          controller: _word,
          onChanged: (_) => setState(() {}),
          onSheet: true,
        ),
        if (_hasFailed) ErrorNote(l.deleteFailed),
        AppButton(
          l.deleteAll,
          isConfirmed && !_isDeleting ? _delete : null,
          kind: AppButtonKind.danger,
        ),
        AppButton(
          l.cancel,
          _isDeleting ? null : () => Navigator.pop(context),
          kind: AppButtonKind.secondary,
        ),
      ],
    );
  }
}

/// Names what there is some of. [counts] is null when it cannot be read.
String _whatIsDeleted(DataCounts? counts, AppLocalizations l) {
  final items = [
    if (counts != null) ...[
      if (counts.wallets > 0) l.walletCount(counts.wallets),
      if (counts.txns > 0) l.txnCount(counts.txns),
      if (counts.budgets > 0) l.budgetCount(counts.budgets),
    ],
  ];
  if (items.isEmpty) return l.deleteAllBodyEmpty;

  var list = items.first;
  for (var i = 1; i < items.length; i++) {
    list = i == items.length - 1
        ? l.listLast(list, items[i])
        : l.listAnd(list, items[i]);
  }
  return l.deleteAllBody(list);
}
