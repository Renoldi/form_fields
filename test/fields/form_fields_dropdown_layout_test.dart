import 'package:flutter_test/flutter_test.dart';
import 'package:form_fields/form_fields.dart';
import 'package:material_ui/material_ui.dart';

/// Regresi: dropdown di layar sempit tidak boleh overflow.
/// Sebelumnya label dropdown (LabelPosition.top) dibatasi lebar intrinsik, sehingga
/// Row di dalam dropdown melampaui lebar 320 dan 390 dp.
void main() {
  for (final width in [320.0, 390.0, 800.0]) {
    testWidgets('dropdown tidak overflow di lebar $width dp', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 1000);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: [
            const FormFieldsLocalizationsDelegate(),
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: const [Locale('id'), Locale('en')],
          locale: const Locale('id'),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FormFieldsDropdown<String?>(
                    label: 'Status',
                    items: const <String?>[null, 'a', 'b'],
                    initialValue: null,
                    isRequired: false,
                    itemLabelBuilder: (id) => id ?? 'Semua Status',
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  }
}
