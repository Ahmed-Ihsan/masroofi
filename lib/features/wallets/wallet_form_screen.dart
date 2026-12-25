import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../core/context.dart';
import '../../core/money.dart';
import '../../core/report_error.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models.dart';
import '../../ui/app_button.dart';
import '../../ui/app_screen.dart';
import '../../ui/app_text_field.dart';
import '../../ui/confirm_dialog.dart';
import '../../ui/discard_dialog.dart';
import '../../ui/empty_sliver.dart';
import '../../ui/error_note.dart';
import '../../ui/load_error.dart';
import '../../ui/money_field.dart';
import '../../ui/page_header.dart';
import '../../ui/toast.dart';
import '../../ui/wallet_card.dart';
import '../../ui/wallet_color_picker.dart';
import 'wallet_providers.dart';

/// Adds a wallet, or edits the one with [id].
class WalletFormScreen extends ConsumerStatefulWidget {
  const WalletFormScreen({super.key, this.id});

  final String? id;

  @override
  ConsumerState<WalletFormScreen> createState() => _WalletFormScreenState();
}

class _WalletFormScreenState extends ConsumerState<WalletFormScreen> {
  /// The last data read. The form stays while the page closes, when its wallet
  /// may be deleted already.
  WalletFormData? _data;

  @override
  Widget build(BuildContext context) {
    final id = widget.id;
    if (id == null) return const _WalletForm(null);

    final l = context.l10n;
    final data = watchWalletForm(ref, id);
    if (data.value case final value?) _data = value;
    if (_data case final data?) return _WalletForm(data);
    return AppScreen(
      header: SubHeader(l.editWallet, close: true),
      slivers: [
        if (data.hasError)
          SliverToBoxAdapter(child: LoadError(() => retryWalletForm(ref, id)))
        else if (data.hasValue)
          EmptySliver(l.walletNotFound),
      ],
    );
  }
}

class _WalletForm extends ConsumerStatefulWidget {
  const _WalletForm(this.data);

  /// Null for a new wallet.
  final WalletFormData? data;

  @override
  ConsumerState<_WalletForm> createState() => _WalletFormState();
}

class _WalletFormState extends ConsumerState<_WalletForm> {
  /// As it was when the form opened.
  late final Wallet? _original = widget.data?.wallet;
  late final _name = TextEditingController(text: _original?.name);
  late WalletColor _color = _original?.color ?? WalletColor.lime;

  /// The last one that could be read, for the card.
  late int _opening = _original?.openingBalance ?? 0;
  bool _isOpeningValid = true;

  /// The same for every attempt to save.
  late final String _id = _original?.id ?? const Uuid().v4();

  /// While working, and after it worked: the page is closing then.
  bool _isBusy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _isUnchanged =>
      _name.text == (_original?.name ?? '') &&
      _color == (_original?.color ?? WalletColor.lime) &&
      _isOpeningValid &&
      _opening == (_original?.openingBalance ?? 0);

  void _onOpening(int? opening) => setState(() {
    _isOpeningValid = opening != null;
    _opening = opening ?? _opening;
  });

  Future<void> _save() => _finish(
    () async {
      final repository = ref.read(walletRepositoryProvider);
      final name = _name.text.trim();
      await repository.save(
        _original?.copyWith(
              name: name,
              color: _color,
              openingBalance: _opening,
            ) ??
            Wallet(
              id: _id,
              name: name,
              color: _color,
              openingBalance: _opening,
              sortOrder: await repository.nextSortOrder(),
            ),
      );
    },
    then: () => context.canPop() ? context.pop() : context.go('/wallets'),
    // A new wallet is seen where this returns to. On the form of a transfer, a
    // message would cover the number pad.
    done: _original == null ? null : context.l10n.saved,
    error: context.l10n.saveFailed,
    doing: 'while saving a wallet',
  );

  Future<void> _archive(WalletFormData data) async {
    final l = context.l10n;
    if (data.balance != 0) {
      final decimals = ref.read(activeCurrencyProvider)?.decimals ?? 0;
      final sign = data.balance < 0 ? '\u2212' : '';
      final isConfirmed = await confirmAction(
        context,
        title: l.archiveTitle(data.wallet.name),
        body: l.archiveBody(
          ltrIsolate('$sign${formatMinor(data.balance, decimals)}'),
        ),
        cancel: l.cancel,
        confirm: l.archive,
      );
      if (!isConfirmed || !mounted) return;
    }
    await _finish(
      () => ref.read(walletRepositoryProvider).setArchived(_id, true),
      then: _leaveWallet,
      done: l.walletArchived,
      error: l.archiveFailed,
      doing: 'while archiving a wallet',
    );
  }

  Future<void> _delete(WalletFormData data) async {
    final l = context.l10n;
    final isConfirmed = await confirmAction(
      context,
      title: l.deleteWalletTitle(data.wallet.name),
      body: l.deleteWalletBody,
      cancel: l.cancel,
      confirm: l.delete,
    );
    if (!isConfirmed || !mounted) return;
    await _finish(
      () => ref.read(walletRepositoryProvider).delete(_id),
      then: _leaveWallet,
      done: l.walletDeleted,
      error: l.deleteFailed,
      doing: 'while deleting a wallet',
    );
  }

  /// Not back to the page of the wallet, which is gone from the list.
  void _leaveWallet() => context.go('/wallets');

  /// Runs [work], then leaves with [then] and the message [done], if any. Or shows
  /// [error] and leaves the page as it was.
  Future<void> _finish(
    Future<void> Function() work, {
    required VoidCallback then,
    required String? done,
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
      await work();
    } catch (exception, stack) {
      reportError(exception, stack, doing);
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _error = error;
      });
      return;
    }
    if (!mounted) return;
    if (done != null) showToast(context, done);
    then();
  }

  Future<void> _askToLeave() async {
    if (_isBusy) return;
    if (await confirmDiscard(context) && mounted) {
      context.canPop() ? context.pop() : context.go('/wallets');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = widget.data;
    final name = _name.text;
    final canSave = name.trim().isNotEmpty && _isOpeningValid && !_isBusy;
    // What the transactions changed stays, whatever it started with.
    final balance = data == null
        ? _opening
        : data.balance - data.wallet.openingBalance + _opening;

    return PopScope(
      canPop: !_isBusy && _isUnchanged,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_askToLeave());
      },
      child: AppScreen(
        gap: 16,
        header: SubHeader(
          data == null ? l.newWallet : l.editWallet,
          close: true,
        ),
        slivers: [
          for (final section in [
            WalletCard(
              name: name.trim().isEmpty ? l.newWallet : name,
              color: _color,
              balance: balance,
              caption: l.currentBalance,
              minHeight: 150,
            ),
            AppTextField(
              label: data == null ? l.walletName : l.name,
              controller: _name,
              onChanged: (_) => setState(() {}),
            ),
            MoneyField(
              label: data == null ? l.walletBalanceNow : l.openingBalance,
              helper: data == null ? null : l.openingBalanceHelp,
              // Empty for a new wallet, not a 0 to delete first.
              initial: _original?.openingBalance,
              emptyValue: 0,
              allowNegative: true,
              onChanged: _onOpening,
            ),
            WalletColorPicker(
              selected: _color,
              onChanged: (color) => setState(() => _color = color),
            ),
          ])
            SliverToBoxAdapter(child: section),
        ],
        bottom: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            if (_error case final error?) ErrorNote(error),
            AppButton(l.save, canSave ? _save : null),
            // The keyboard leaves no room for the rest.
            if (data != null &&
                !data.wallet.archived &&
                MediaQuery.viewInsetsOf(context).bottom == 0)
              _removal(data),
          ],
        ),
      ),
    );
  }

  /// Archiving, or deleting when no transaction needs the wallet.
  Widget _removal(WalletFormData data) {
    final l = context.l10n;
    final canRemove = !data.isLastActive && !_isBusy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (data.hasTxns)
          AppButton(
            l.archiveWallet,
            canRemove ? () => _archive(data) : null,
            kind: AppButtonKind.quiet,
            icon: 'archive',
          )
        else
          AppButton(
            l.deleteWallet,
            canRemove ? () => _delete(data) : null,
            kind: AppButtonKind.quiet,
            icon: 'trash',
          ),
        if (data.isLastActive)
          Text(
            l.onlyActiveWallet,
            textAlign: TextAlign.center,
            style: appText(13, 20, FontWeight.w400, context.tokens.ink2),
          ),
      ],
    );
  }
}
