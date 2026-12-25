import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../app/today.dart';
import '../../core/context.dart';
import '../../core/date_labels.dart';
import '../../core/local_date.dart';
import '../../core/money.dart';
import '../../core/report_error.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models.dart';
import '../../ui/app_button.dart';
import '../../ui/app_icon.dart';
import '../../ui/app_screen.dart';
import '../../ui/budget_alert_toast.dart';
import '../../ui/circle_button.dart';
import '../../ui/delete_txn.dart';
import '../../ui/discard_dialog.dart';
import '../../ui/error_note.dart';
import '../../ui/money_text.dart';
import '../../ui/number_pad.dart';
import '../../ui/page_header.dart';
import '../../ui/pressable.dart';
import '../../ui/segmented_choice.dart';
import 'category_grid.dart';
import 'category_picker_sheet.dart';
import 'note_sheet.dart';
import 'transfer_wallets.dart';
import 'txn_form_controller.dart';
import 'wallet_picker_sheet.dart';

/// Adds a transaction, or edits the one with [id].
class TxnFormScreen extends ConsumerWidget {
  const TxnFormScreen({super.key, this.id, this.type, this.walletId});

  final String? id;

  /// What a new transaction starts with.
  final TxnType? type;
  final String? walletId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final data = ref.watch(txnFormDataProvider(id));
    final wallets = ref.watch(walletsProvider);
    final categories = ref.watch(categoriesProvider);
    // Kept while the form is open: its message after saving names them.
    ref.watch(activeCurrencyProvider);

    final title = id == null ? l.newTxn : l.editTxn;
    if (data.hasError || wallets.hasError || categories.hasError) {
      return _Message(
        title: title,
        text: l.openFailedTitle,
        onRetry: () => ref
          ..invalidate(txnFormDataProvider(id))
          ..invalidate(walletsProvider)
          ..invalidate(categoriesProvider),
      );
    }
    if (!data.hasValue || !wallets.hasValue || !categories.hasValue) {
      // For a moment only.
      return _Message(title: title);
    }
    return switch (data.requireValue) {
      null => _Message(title: title, text: l.txnNotFound),
      final data => _TxnForm(
        title: title,
        data: data,
        wallets: wallets.requireValue,
        categories: categories.requireValue,
        type: type ?? TxnType.expense,
        walletId: walletId,
      ),
    };
  }
}

/// The page without a form.
class _Message extends StatelessWidget {
  const _Message({required this.title, this.text, this.onRetry});

  final String title;
  final String? text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => AppScreen(
    topSpace: 20,
    header: SubHeader(title, close: true),
    slivers: [
      if (text case final text?)
        SliverPadding(
          padding: const EdgeInsets.only(top: 40),
          sliver: SliverToBoxAdapter(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: appText(16, 26, FontWeight.w400, context.tokens.ink2),
            ),
          ),
        ),
    ],
    bottom: onRetry == null ? null : AppButton(context.l10n.retry, onRetry),
  );
}

class _TxnForm extends ConsumerStatefulWidget {
  const _TxnForm({
    required this.title,
    required this.data,
    required this.wallets,
    required this.categories,
    required this.type,
    required this.walletId,
  });

  final String title;

  /// Read when the form opens, and not after that.
  final TxnFormData data;

  /// These follow the database: one can be added from the form.
  final List<Wallet> wallets;
  final List<TxnCategory> categories;
  final TxnType type;
  final String? walletId;

  @override
  ConsumerState<_TxnForm> createState() => _TxnFormState();
}

class _TxnFormState extends ConsumerState<_TxnForm> {
  late final Txn? _original = widget.data.original;
  late final int _decimals = ref.read(activeCurrencyProvider)?.decimals ?? 0;
  late final TxnDraft _initial = _startingDraft();
  late TxnDraft _draft = _initial;

  /// The same for every attempt to save.
  late final String _id = _original?.id ?? const Uuid().v4();

  /// While saving or deleting, and after it worked: the page is closing then.
  bool _isBusy = false;
  String? _error;

  TxnDraft _startingDraft() {
    if (_original case final original?) return TxnDraft.of(original, _decimals);
    final isKnown = widget.wallets.any(
      (w) => w.id == widget.walletId && !w.archived,
    );
    return TxnDraft(
      type: widget.type,
      amount: AmountInput(_decimals),
      walletId: isKnown ? widget.walletId : widget.data.defaultWalletId,
    );
  }

  /// The active wallets, and the archived ones this transaction already has.
  List<Wallet> get _wallets => [
    for (final wallet in widget.wallets)
      if (!wallet.archived ||
          wallet.id == _original?.walletId ||
          wallet.id == _original?.toWalletId)
        wallet,
  ];

  /// Likewise for the categories of the current type.
  List<TxnCategory> get _categories => [
    for (final category in widget.categories)
      if (category.type == _draft.categoryType &&
          (!category.archived || category.id == _original?.categoryId))
        category,
  ];

  void _change(TxnDraft Function(TxnDraft draft) change) => setState(() {
    _draft = change(_draft);
    _error = null;
  });

  Future<void> _save() => _finish(
    (draft) async {
      final alert = await ref
          .read(txnRepositoryProvider)
          .save(
            draft.toTxn(
              id: _id,
              today: ref.read(todayProvider),
              now: ref.read(nowProvider)(),
            ),
            today: ref.read(todayProvider),
          );
      if (mounted) showSaveResult(context, alert);
    },
    error: context.l10n.saveFailed,
    doing: 'while saving a transaction',
  );

  Future<void> _delete() => _finish(
    (_) => deleteTxnWithUndo(context, ref, _original!),
    error: context.l10n.deleteFailed,
    doing: 'while deleting a transaction',
  );

  /// Runs [work] and closes the page, or shows [error] and leaves it as it was.
  Future<void> _finish(
    Future<void> Function(TxnDraft draft) work, {
    required String error,
    required String doing,
  }) async {
    // A second tap can come before the buttons are disabled.
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      await work(_draft.completedFrom(_wallets));
    } catch (exception, stack) {
      reportError(exception, stack, doing);
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _error = error;
      });
      return;
    }
    if (mounted) _close();
  }

  void _close() => context.canPop() ? context.pop() : context.go('/');

  Future<void> _askToLeave() async {
    if (_isBusy) return;
    if (await confirmDiscard(context) && mounted) _close();
  }

  Future<void> _pickDate() async {
    final today = ref.read(todayProvider);
    final shown = _draft.date ?? today;
    // It was saved before the phone's clock was moved back.
    final initial = shown.isAfter(today) ? today : shown;
    final first = LocalDate(2000, 1, 1);
    DateTime local(LocalDate d) => DateTime(d.year, d.month, d.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: local(initial),
      firstDate: local(initial.isBefore(first) ? initial : first),
      lastDate: local(today),
      currentDate: local(today),
    );
    if (picked == null || !mounted) return;
    final date = LocalDate.fromDateTime(picked);
    if (date != shown) _change((d) => d.copyWith(date: date));
  }

  Future<void> _editNote() async {
    final note = await showNoteSheet(context, _draft.note);
    if (note == null || !mounted) return;
    _change((d) => d.copyWith(note: () => note.isEmpty ? null : note));
  }

  Future<void> _showAllCategories() async {
    final category = await showCategoryPicker(
      context,
      type: _draft.categoryType!,
      categories: _categories,
      selectedId: _draft.categoryId,
    );
    if (category == null || !mounted) return;
    _change((d) => d.copyWith(categoryId: () => category.id));
  }

  /// [apply] gives the draft the id of the chosen wallet.
  Future<void> _pickWallet(
    String title,
    String? selectedId,
    TxnDraft Function(TxnDraft draft, String id) apply,
  ) async {
    final wallet = await showWalletPicker(
      context,
      title: title,
      wallets: _wallets,
      selectedId: selectedId,
    );
    if (wallet == null || !mounted) return;
    _change((d) => apply(d.completedFrom(_wallets), wallet.id));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final tokens = context.tokens;
    final draft = _draft.completedFrom(_wallets);
    final isEdit = _original != null;
    final isUnchanged = draft.isSameAs(
      _initial.completedFrom(_wallets),
      ref.watch(todayProvider),
    );

    return PopScope(
      canPop: !_isBusy && isUnchanged,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_askToLeave());
      },
      child: AppScreen(
        topSpace: 20,
        bottomSpace: 18,
        gap: 12,
        // The keyboard is only for the sheets above the page.
        avoidKeyboard: false,
        header: SubHeader(
          widget.title,
          close: true,
          action: isEdit
              ? CircleButton(
                  'trash',
                  l.deleteTxn,
                  _isBusy ? null : _delete,
                  color: tokens.danger,
                )
              : null,
        ),
        slivers: [
          for (final section in [
            SegmentedChoice<TxnType>(
              label: l.txnType,
              options: [
                (TxnType.expense, l.expense),
                (TxnType.income, l.income),
                (TxnType.transfer, l.transfer),
              ],
              selected: draft.type,
              onChanged: (type) => _change((d) => d.withType(type)),
            ),
            _amount(draft),
            if (draft.isTransfer) _sides(draft) else _categoryGrid(draft),
            _options(draft),
          ])
            SliverToBoxAdapter(child: section),
        ],
        bottom: Column(
          spacing: 12,
          children: [
            NumberPad(
              decimals: _decimals,
              onKey: (key) =>
                  _change((d) => d.copyWith(amount: d.amount.press(key))),
              onBackspace: () =>
                  _change((d) => d.copyWith(amount: d.amount.backspace())),
            ),
            if (_error case final error?) ErrorNote(error),
            AppButton(
              isEdit
                  ? l.saveChanges
                  : draft.isTransfer
                  ? l.saveTransfer
                  : l.save,
              draft.canSave && !_isBusy ? _save : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _amount(TxnDraft draft) {
    final tokens = context.tokens;
    final amount = draft.amount;
    return Semantics(
      liveRegion: true,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          // It is large enough already, and would hide the categories.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: MoneyText(
              amount.minor,
              typed: amount.display,
              showCurrency: true,
              currencySize: 18,
              currencyColor: tokens.ink2,
              alignment: Alignment.center,
              style: appText(
                54,
                66,
                FontWeight.w600,
                amount.raw.isEmpty ? tokens.ink2 : tokens.ink,
              ).copyWith(letterSpacing: -1.2),
            ),
          ),
        ),
      ),
    );
  }

  Widget _categoryGrid(TxnDraft draft) {
    final categories = _categories;
    return CategoryGrid(
      categories: mostUsedCategories(
        categories,
        widget.data.categoryUse,
        mustShow: [
          ...categories.where((c) => c.id == draft.categoryId),
          ...categories.where((c) => c.id == _original?.categoryId),
        ],
      ),
      selectedId: draft.categoryId,
      onSelect: (category) =>
          _change((d) => d.copyWith(categoryId: () => category.id)),
      onShowAll: _showAllCategories,
    );
  }

  Widget _sides(TxnDraft draft) {
    final l = context.l10n;
    final from = _walletWith(draft.walletId);
    final to = _walletWith(draft.toWalletId);
    if (from == null || to == null) {
      return SecondWalletNeeded(
        onAdd: () => context.push<void>('/wallets/new'),
      );
    }
    return TransferWallets(
      from: from,
      to: to,
      onFrom: () => _pickWallet(
        l.fromWallet,
        from.id,
        (draft, id) => draft.withWallet(id),
      ),
      onTo: () =>
          _pickWallet(l.toWallet, to.id, (draft, id) => draft.withToWallet(id)),
      onSwap: () => _change((d) => d.completedFrom(_wallets).swapped()),
    );
  }

  Wallet? _walletWith(String? id) =>
      widget.wallets.where((w) => w.id == id).firstOrNull;

  Widget _options(TxnDraft draft) {
    final l = context.l10n;
    final today = ref.watch(todayProvider);
    final date = draft.date ?? today;
    final wallet = _walletWith(draft.walletId);
    final options = [
      if (!draft.isTransfer && wallet != null)
        _Option(
          icon: 'wallet',
          text: wallet.name,
          spoken: '${l.wallet}: ${wallet.name}',
          onTap: () => _pickWallet(
            l.wallet,
            wallet.id,
            (draft, id) => draft.withWallet(id),
          ),
        ),
      _Option(
        icon: 'calendar',
        text: shortDayLabel(date, today, l),
        spoken: '${l.date}: ${dayLabel(date, today, l)}',
        onTap: _pickDate,
      ),
      _Option(
        icon: 'note',
        text: draft.note ?? l.note,
        spoken: draft.note == null ? l.note : '${l.note}: ${draft.note}',
        isEmpty: draft.note == null,
        onTap: _editNote,
      ),
    ];
    return isLargeText(context)
        ? Column(spacing: 8, children: options)
        : Row(
            spacing: 8,
            children: [for (final option in options) Expanded(child: option)],
          );
  }
}

/// A small button that shows its current value.
class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.text,
    required this.spoken,
    required this.onTap,
    this.isEmpty = false,
  });

  final String icon;
  final String text;

  /// What the value is for, then the value.
  final String spoken;
  final VoidCallback onTap;

  /// Whether [text] only names what can be added.
  final bool isEmpty;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final color = isEmpty ? tokens.ink2 : tokens.ink;
    final radius = BorderRadius.circular(18);
    return Pressable(
      onTap: onTap,
      label: spoken,
      borderRadius: radius,
      child: Ink(
        decoration: BoxDecoration(color: tokens.s1, borderRadius: radius),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 7,
            children: [
              AppIcon(icon, size: 18, color: color, strokeWidth: 2),
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: appText(14, 21, FontWeight.w500, color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
