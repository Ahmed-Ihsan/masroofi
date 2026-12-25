import 'package:material_ui/material_ui.dart';

import '../../core/context.dart';
import '../../ui/app_button.dart';
import '../../ui/app_sheet.dart';
import '../../ui/app_text_field.dart';

/// Writes the note of a transaction. Returns it without outer spaces, empty
/// when it was cleared, or null when the sheet is closed without saving.
Future<String?> showNoteSheet(BuildContext context, String? note) =>
    showAppSheet<String>(
      context,
      title: context.l10n.note,
      builder: (_) => _NoteForm(note ?? ''),
    );

class _NoteForm extends StatefulWidget {
  const _NoteForm(this.initial);

  final String initial;

  @override
  State<_NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends State<_NoteForm> {
  late final _note = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() => Navigator.pop(context, _note.text.trim());

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 18,
    children: [
      AppTextField(
        label: context.l10n.noteLabel,
        controller: _note,
        onSubmitted: (_) => _save(),
        // Plain text, so the keyboard has "done" in place of a new line.
        keyboardType: TextInputType.text,
        maxLines: 4,
        autofocus: true,
        onSheet: true,
      ),
      AppButton(context.l10n.save, _save),
    ],
  );
}
