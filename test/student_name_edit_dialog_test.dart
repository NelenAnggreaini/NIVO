import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/widgets/student_name_edit_dialog.dart';

void main() {
  testWidgets('name dialog closes and reopens without lifecycle errors', (
    tester,
  ) async {
    String? submittedName;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                submittedName = await showDialog<String>(
                  context: context,
                  builder: (_) =>
                      const StudentNameEditDialog(initialName: 'Nama Lama'),
                );
              },
              child: const Text('Ubah nama'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Ubah nama'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Nama sementara');
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(submittedName, isNull);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Ubah nama'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Nama Baru');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(submittedName, 'Nama Baru');
    expect(tester.takeException(), isNull);
  });
}
