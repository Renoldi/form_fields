import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_fields/src/utilities/enums.dart';
import 'package:form_fields/src/utilities/theme_helpers.dart';

void main() {
  const color = Color(0xFF79747E);

  test('outline and underline fields use the shared frame width', () {
    final outline =
        buildFieldBorder(BorderType.outlineInputBorder, color: color)
            as OutlineInputBorder;
    expect(
      outline.borderSide,
      const BorderSide(color: color, width: kFieldBorderWidth),
    );

    final underline =
        buildFieldBorder(BorderType.underlineInputBorder, color: color)
            as UnderlineInputBorder;
    expect(
      underline.borderSide,
      const BorderSide(color: color, width: kFieldBorderWidth),
    );
  });

  test('focused field uses the focused frame width', () {
    final focused = buildFieldBorder(
      BorderType.outlineInputBorder,
      color: color,
      isFocused: true,
    ) as OutlineInputBorder;
    expect(focused.borderSide.width, kFieldFocusedBorderWidth);
  });

  test('BorderType.none draws no border', () {
    expect(buildFieldBorder(BorderType.none, color: color), InputBorder.none);
  });
}
