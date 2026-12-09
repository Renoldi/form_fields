// Visual dump of the field label and hint cases. It writes a PNG for manual
// review and asserts only that the file was written.
//
// Output: build/test_output/hint_visual.png, or the path in HINT_VISUAL_OUT.
// Roboto is loaded from the Flutter SDK when FLUTTER_ROOT is set, which makes
// the text readable. Without it the default test font is used.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:form_fields/form_fields.dart';

final _out =
    Platform.environment['HINT_VISUAL_OUT'] ??
    'build/test_output/hint_visual.png';

void main() {
  testWidgets('render hint cases to PNG', (tester) async {
    final root = Platform.environment['FLUTTER_ROOT'];
    final fontFile = root == null
        ? null
        : File('$root/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf');
    if (fontFile != null && fontFile.existsSync()) {
      final fontBytes = fontFile.readAsBytesSync();
      final loader = FontLoader('Roboto')
        ..addFont(
          Future.value(ByteData.view(Uint8List.fromList(fontBytes).buffer)),
        );
      await loader.load();
    }

    final boundaryKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'Roboto'),
        builder: (context, child) => DefaultTextStyle(
          style: const TextStyle(
            fontFamily: 'Roboto',
            color: Color(0xFF000000),
          ),
          child: child!,
        ),
        home: Scaffold(
          body: RepaintBoundary(
            key: boundaryKey,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('1. none (label hidden)'),
                  FormFields<String>(
                    label: 'nama',
                    labelPosition: LabelPosition.none,
                    onChanged: (_) {},
                  ),
                  const Text('2. top (label above)'),
                  FormFields<String>(
                    label: 'nama',
                    labelPosition: LabelPosition.top,
                    onChanged: (_) {},
                  ),
                  const Text('3. inBorder, required, FOCUSED and empty'),
                  FormFields<String>(
                    label: 'nama',
                    isRequired: true,
                    labelPosition: LabelPosition.inBorder,
                    onChanged: (_) {},
                  ),
                  const Text('4. no label'),
                  FormFields<String>(onChanged: (_) {}),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // Focus the inBorder field (third input) so the floating label is shown.
    await tester.tap(find.byType(EditableText).at(2));
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      final boundary =
          boundaryKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File(_out)
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
    });
    expect(File(_out).existsSync(), isTrue);
  });
}
