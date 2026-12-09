import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:form_fields/src/buttons/app_button.dart';
import 'package:form_fields/src/utilities/enums.dart';
import 'package:form_fields/src/utilities/theme_helpers.dart';

/// Renders [child] at 1x and returns the darkest luminance on the top and
/// bottom edge rows of [target], measured at a column away from any text.
Future<({int top, int bottom})> _edgeDarkness(
  WidgetTester tester,
  Finder target,
  GlobalKey boundaryKey,
) async {
  final rect = tester.getRect(target);
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(boundaryKey),
  );
  final raw = await tester.runAsync(() async {
    final img = await boundary.toImage(pixelRatio: 1);
    final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    return (img.width, data!.buffer.asUint8List());
  });
  final (width, pixels) = raw!;

  int darkest(int row, int x) {
    var min = 255;
    for (var y = row - 1; y <= row + 1; y++) {
      if (y < 0 || y * width * 4 >= pixels.length) continue;
      final i = (y * width + x) * 4;
      final lum = (pixels[i] + pixels[i + 1] + pixels[i + 2]) ~/ 3;
      if (lum < min) min = lum;
    }
    return min;
  }

  final x = (rect.left + 60).round();
  return (
    top: darkest(rect.top.round(), x),
    bottom: darkest((rect.bottom - 1).round(), x),
  );
}

void main() {
  // Fractional top offsets put a 1 px line across two device rows at 1x. A
  // border that is at least 2 px always keeps one row at full strength.
  for (final offset in [0.25, 0.5, 0.75]) {
    testWidgets(
      'outlined AppButton border is fully visible at 1x (offset $offset)',
      (tester) async {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(390, 200);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final boundaryKey = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundaryKey,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              home: Scaffold(
                body: Padding(
                  padding: EdgeInsets.fromLTRB(16, 16 + offset, 16, 16),
                  child: const AppButton(
                    type: AppButtonType.outlined,
                    text: 'Keluar',
                    onPressed: null,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        final scheme = Theme.of(
          tester.element(find.byType(OutlinedButton)),
        ).colorScheme;
        final lum =
            (scheme.outline.r * 255 +
                scheme.outline.g * 255 +
                scheme.outline.b * 255) /
            3;
        final edges = await _edgeDarkness(
          tester,
          find.byType(OutlinedButton),
          boundaryKey,
        );

        // Allow some anti-aliasing, but not a faded half-pixel line.
        expect(edges.top, lessThanOrEqualTo(lum + 20), reason: 'top edge');
        expect(edges.bottom, lessThanOrEqualTo(lum + 20), reason: 'bottom edge');
      },
    );
  }

  testWidgets('outlined field frame is fully visible at 1x (offset 0.5)', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 200);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const color = Color(0xFF79747E);
    final boundaryKey = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16.5, 16, 16),
              child: TextField(
                decoration: InputDecoration(
                  border: buildFieldBorder(
                    BorderType.outlineInputBorder,
                    color: color,
                  ),
                  enabledBorder: buildFieldBorder(
                    BorderType.outlineInputBorder,
                    color: color,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final edges = await _edgeDarkness(tester, find.byType(TextField), boundaryKey);
    const lum = (0x79 + 0x74 + 0x7E) ~/ 3;
    expect(edges.top, lessThanOrEqualTo(lum + 20), reason: 'top edge');
    expect(edges.bottom, lessThanOrEqualTo(lum + 20), reason: 'bottom edge');
  });
}
