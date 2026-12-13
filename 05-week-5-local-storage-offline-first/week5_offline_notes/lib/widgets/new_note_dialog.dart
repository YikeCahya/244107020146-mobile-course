import 'package:flutter/material.dart';
import 'package:week5_offline_notes/core/validate.dart';

class NewNoteDialog extends StatefulWidget {
  const NewNoteDialog({super.key});

  @override
  State<NewNoteDialog> createState() => _NewNoteDialogState();
}

class _NewNoteDialogState extends State<NewNoteDialog> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  String? _titleError;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Catatan baru'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Judul',
              errorText: _titleError,
            ),
            onChanged: (_) {
              if (_titleError != null) {
                setState(() => _titleError = null);
              }
            },
          ),
          TextField(
            controller: _bodyController,
            decoration: const InputDecoration(labelText: 'Isi catatan'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            final titleError = validateNoteTitle(_titleController.text);
            if (titleError != null) {
              setState(() => _titleError = titleError);
              return;
            }

            Navigator.pop(context, (
              _titleController.text.trim(),
              _bodyController.text.trim(),
            ));
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
