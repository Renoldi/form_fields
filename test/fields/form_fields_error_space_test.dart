import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:form_fields/form_fields.dart';

const _belowKey = Key('below-field');

/// Hosts one text [FormFields] inside a [Form], with a marker widget below it.
/// The test sets [_ErrorHostState.setExternalError] to act as the app's server
/// error, and every call of onErrorVisibilityChanged is recorded in [reports].
class _ErrorHost extends StatefulWidget {
  const _ErrorHost({
    required this.reports,
    this.isRequired = true,
    this.initialValue,
    this.labelPosition = LabelPosition.none,
    this.multiLine = 0,
  });

  final List<bool> reports;
  final bool isRequired;
  final String? initialValue;
  final LabelPosition labelPosition;
  final int multiLine;

  @override
  State<_ErrorHost> createState() => _ErrorHostState();
}

class _ErrorHostState extends State<_ErrorHost> {
  final formKey = GlobalKey<FormState>();
  String? externalError;

  void setExternalError(String? text) => setState(() => externalError = text);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Form(
          key: formKey,
          child: Column(
            children: [
              FormFields<String>(
                label: 'Nama',
                isRequired: widget.isRequired,
                currentValue: widget.initialValue,
                externalErrorText: externalError,
                labelPosition: widget.labelPosition,
                multiLine: widget.multiLine,
                onChanged: (_) {},
                onErrorVisibilityChanged: widget.reports.add,
              ),
              const Text('bawah', key: _belowKey),
            ],
          ),
        ),
      ),
    );
  }
}

/// Height of the text field. The single-line field is laid out in a SizedBox of
/// the field height plus the error space, and the text field fills it.
double _fieldHeight(WidgetTester tester) =>
    tester.getSize(find.byType(TextFormField)).height;

/// Space between the bottom of the text field and the marker below it.
double _gapBelowField(WidgetTester tester) =>
    tester.getTopLeft(find.byKey(_belowKey)).dy -
    tester.getBottomLeft(find.byType(TextFormField)).dy;

_ErrorHostState _host(WidgetTester tester) =>
    tester.state<_ErrorHostState>(find.byType(_ErrorHost));

void main() {
  testWidgets('single-line field without an error reserves no extra space', (
    tester,
  ) async {
    final reports = <bool>[];
    await tester.pumpWidget(_ErrorHost(reports: reports));
    await tester.pumpAndSettle();

    expect(_fieldHeight(tester), kFieldHeightMedium);
    expect(reports, isEmpty);
  });

  testWidgets('failed validation adds 20 dp and reports true', (tester) async {
    final reports = <bool>[];
    await tester.pumpWidget(_ErrorHost(reports: reports));
    await tester.pumpAndSettle();

    expect(_host(tester).formKey.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();

    expect(_fieldHeight(tester), kFieldHeightMedium + 20);
    expect(reports, [true]);
  });

  testWidgets('typing in a valid field does not change the height', (
    tester,
  ) async {
    final reports = <bool>[];
    await tester.pumpWidget(_ErrorHost(reports: reports, initialValue: 'Ana'));
    await tester.pumpAndSettle();
    expect(_host(tester).formKey.currentState!.validate(), isTrue);
    await tester.pumpAndSettle();

    for (final text in ['Ana B', 'Ana Bu', 'Ana Bud']) {
      await tester.enterText(find.byType(TextFormField), text);
      // Let the debounced send of the typed text run.
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(_fieldHeight(tester), kFieldHeightMedium, reason: text);
    }
    expect(reports, isEmpty);
  });

  testWidgets('a valid value again after an error reports false', (
    tester,
  ) async {
    final reports = <bool>[];
    await tester.pumpWidget(_ErrorHost(reports: reports));
    await tester.pumpAndSettle();
    expect(_host(tester).formKey.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(reports, [true]);

    await tester.enterText(find.byType(TextFormField), 'Ana');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(reports, [true, false]);
    expect(_fieldHeight(tester), kFieldHeightMedium);
  });

  testWidgets('a changed externalErrorText validates again and reports', (
    tester,
  ) async {
    final reports = <bool>[];
    await tester.pumpWidget(_ErrorHost(reports: reports, isRequired: false));
    await tester.pumpAndSettle();

    _host(tester).setExternalError('NIK sudah terdaftar');
    await tester.pumpAndSettle();

    expect(find.text('NIK sudah terdaftar'), findsOneWidget);
    expect(_fieldHeight(tester), kFieldHeightMedium + 20);
    expect(reports, [true]);

    _host(tester).setExternalError(null);
    await tester.pumpAndSettle();

    expect(find.text('NIK sudah terdaftar'), findsNothing);
    expect(_fieldHeight(tester), kFieldHeightMedium);
    expect(reports, [true, false]);
  });

  testWidgets('clearing a required field shows its error and reports it', (
    tester,
  ) async {
    final reports = <bool>[];
    await tester.pumpWidget(_ErrorHost(reports: reports, initialValue: 'Ana'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    // The field validates itself after the clear, so the error is shown and
    // reported at the same time.
    expect(
      tester.state<FormFieldState<String>>(find.byType(TextFormField)).hasError,
      isTrue,
    );
    expect(_fieldHeight(tester), kFieldHeightMedium + 20);
    expect(reports, [true]);
  });

  testWidgets('single-line field with a label leaves no gap below it', (
    tester,
  ) async {
    final reports = <bool>[];
    await tester.pumpWidget(
      _ErrorHost(reports: reports, labelPosition: LabelPosition.top),
    );
    await tester.pumpAndSettle();

    expect(_gapBelowField(tester), 0);
    expect(reports, isEmpty);
  });

  testWidgets(
    'single-line field with a label keeps its error inside the space',
    (tester) async {
      final reports = <bool>[];
      await tester.pumpWidget(
        _ErrorHost(reports: reports, labelPosition: LabelPosition.top),
      );
      await tester.pumpAndSettle();
      expect(_host(tester).formKey.currentState!.validate(), isFalse);
      await tester.pumpAndSettle();

      expect(_fieldHeight(tester), kFieldHeightMedium + 20);
      expect(_gapBelowField(tester), 0);
      expect(reports, [true]);
    },
  );

  testWidgets(
    'multi-line field keeps its 20 dp bottom margin and reports errors',
    (tester) async {
      final reports = <bool>[];
      await tester.pumpWidget(
        _ErrorHost(
          reports: reports,
          labelPosition: LabelPosition.top,
          multiLine: 3,
        ),
      );
      await tester.pumpAndSettle();
      expect(_gapBelowField(tester), 20);
      expect(reports, isEmpty);

      expect(_host(tester).formKey.currentState!.validate(), isFalse);
      await tester.pumpAndSettle();

      expect(_gapBelowField(tester), 20);
      expect(reports, [true]);
    },
  );
}
