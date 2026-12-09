import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_fields/src/buttons/app_button.dart';

BorderSide _sideOf(WidgetTester tester) {
  final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
  return button.style!.side!.resolve(<WidgetState>{WidgetState.disabled})!;
}

void main() {
  testWidgets('outlined AppButton keeps a visible border when onPressed is null',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: AppButton(
          type: AppButtonType.outlined,
          text: 'Keluar',
          onPressed: null,
        ),
      ),
    ));
    final scheme = Theme.of(tester.element(find.byType(OutlinedButton)))
        .colorScheme;

    expect(
      _sideOf(tester),
      BorderSide(color: scheme.outline, width: kOutlinedButtonBorderWidth),
    );
  });

  testWidgets('outlined AppButton keeps a visible border while loading',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: AppButton(
          type: AppButtonType.outlined,
          text: 'Keluar',
          isLoading: true,
          onPressed: () {},
        ),
      ),
    ));
    final scheme = Theme.of(tester.element(find.byType(OutlinedButton)))
        .colorScheme;

    expect(
      _sideOf(tester),
      BorderSide(color: scheme.outline, width: kOutlinedButtonBorderWidth),
    );
  });

  testWidgets('caller side color is kept when the button is disabled',
      (tester) async {
    const red = Color(0xFFD32F2F);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: AppButton(
          type: AppButtonType.outlined,
          text: 'Keluar',
          onPressed: null,
          style: OutlinedButton.styleFrom(
            foregroundColor: red,
            side: const BorderSide(color: red),
          ),
        ),
      ),
    ));

    expect(
      _sideOf(tester),
      const BorderSide(color: red, width: kOutlinedButtonBorderWidth),
    );
  });

  testWidgets('a thin caller side is widened to the minimum width',
      (tester) async {
    const red = Color(0xFFD32F2F);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: AppButton(
          type: AppButtonType.outlined,
          text: 'Keluar',
          onPressed: null,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: red, width: 1),
          ),
        ),
      ),
    ));

    expect(
      _sideOf(tester),
      const BorderSide(color: red, width: kOutlinedButtonBorderWidth),
    );
  });

  testWidgets('a BorderStyle.none side stays hidden', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: AppButton(
          type: AppButtonType.outlined,
          text: 'Keluar',
          onPressed: () {},
          style: OutlinedButton.styleFrom(side: BorderSide.none),
        ),
      ),
    ));

    final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
    expect(
      button.style!.side!.resolve(<WidgetState>{})!.style,
      BorderStyle.none,
    );
  });
}
