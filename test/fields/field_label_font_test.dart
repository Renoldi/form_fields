import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_fields/form_fields.dart';

void main() {
  testWidgets('top label is a Text, so it inherits the app font', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FormFields<String>(
            label: 'nama',
            labelPosition: LabelPosition.top,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();

    // RichText ignores DefaultTextStyle, so the label fell back to the
    // default font. Text.rich inherits it.
    expect(find.text('Nama'), findsOneWidget);
  });
}
