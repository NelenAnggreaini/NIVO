import 'package:flutter/material.dart';

class StudentNameEditDialog extends StatefulWidget {
  const StudentNameEditDialog({super.key, required this.initialName});

  final String initialName;

  @override
  State<StudentNameEditDialog> createState() => _StudentNameEditDialogState();
}

class _StudentNameEditDialogState extends State<StudentNameEditDialog> {
  final _formKey = GlobalKey<FormState>();
  String? _submittedName;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah nama'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          initialValue: widget.initialName,
          autofocus: true,
          maxLength: 80,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Nama lengkap'),
          onSaved: (value) => _submittedName = value?.trim(),
          validator: (value) {
            final name = value?.trim() ?? '';
            if (name.length < 2) return 'Nama minimal 2 karakter.';
            if (name.length > 80) return 'Nama maksimal 80 karakter.';
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            final form = _formKey.currentState!;
            if (form.validate()) {
              form.save();
              Navigator.pop(context, _submittedName);
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
