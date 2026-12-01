import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:form_fields/form_fields.dart';

const _out =
    '/private/tmp/claude-501/-Users-it-07-Documents-enerren-form-fields/43cf9d3d-3b3d-43b1-be6d-9ddbca39e4d1/scratchpad/hint_visual.png';

void main() {
  testWidgets('render hint cases to PNG', (tester) async {
    final fontBytes = File(
      '/Users/it-07/flutter/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
    ).readAsBytesSync();
    final loader = FontLoader('Roboto')
      ..addFont(
        Future.value(ByteData.view(Uint8List.fromList(fontBytes).buffer)),
      );
    await loader.load();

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
      File(_out).writeAsBytesSync(data!.buffer.asUint8List());
    });
    expect(File(_out).existsSync(), isTrue);
  });
}
