import 'package:flutter_test/flutter_test.dart';
import 'package:form_fields/form_fields.dart';
import 'package:material_ui/material_ui.dart';

const _belowKey = Key('below-field');
const _serverError = 'Galat server';
const _longError =
    'Email ini sudah terdaftar di sistem dan tidak bisa dipakai lagi, '
    'silakan gunakan alamat email lain untuk melanjutkan pendaftaran';

/// Which field the host builds. Each one has the same label and marker below it,
/// so the tests can compare them.
enum _Kind { text, dropdown, filterDropdown, multi }

/// Hosts one selection field (or the text field) with a marker widget below it.
/// [externalError] is the server error the field starts with. The test changes
/// it through [_SelectionHostState.setExternalError].
class _SelectionHost extends StatefulWidget {
  const _SelectionHost({required this.kind, this.externalError});

  final _Kind kind;
  final String? externalError;

  @override
  State<_SelectionHost> createState() => _SelectionHostState();
}

class _SelectionHostState extends State<_SelectionHost> {
  late String? externalError = widget.externalError;

  void setExternalError(String? text) => setState(() => externalError = text);

  @override
  Widget build(BuildContext context) {
    final field = switch (widget.kind) {
      _Kind.text => FormFields<String>(
        label: 'Jenis',
        labelPosition: LabelPosition.top,
        onChanged: (_) {},
        externalErrorText: externalError,
      ),
      _Kind.dropdown => FormFieldsDropdown<String>(
        label: 'Jenis',
        items: const ['a', 'b'],
        onChanged: (_) {},
        externalErrorText: externalError,
      ),
      _Kind.filterDropdown => FormFieldsDropdown<String>(
        label: 'Jenis',
        items: const ['a', 'b'],
        onChanged: (_) {},
        enableFilter: true,
        externalErrorText: externalError,
      ),
      _Kind.multi => FormFieldsDropdownMulti<String>(
        label: 'Jenis',
        items: const ['a', 'b'],
        onChanged: (_) {},
        externalErrorText: externalError,
      ),
    };
    return MaterialApp(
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
              field,
              const Text('bawah', key: _belowKey),
            ],
          ),
        ),
      ),
    );
  }
}

_SelectionHostState _host(WidgetTester tester) =>
    tester.state<_SelectionHostState>(find.byType(_SelectionHost));

/// Top of the marker below the field. A change here is the field's height change.
double _belowTop(WidgetTester tester) =>
    tester.getTopLeft(find.byKey(_belowKey)).dy;

/// Color of the outline the field draws now. InputDecorator draws errorBorder
/// while the decoration has an errorText, and enabledBorder otherwise.
Color _outlineColor(WidgetTester tester) {
  final decoration = tester
      .widget<InputDecorator>(find.byType(InputDecorator).first)
      .decoration;
  final border = decoration.errorText != null
      ? decoration.errorBorder
      : decoration.enabledBorder;
  return (border as OutlineInputBorder).borderSide.color;
}

/// Color the error text is drawn in, after the inherited style is merged in.
Color? _errorTextColor(WidgetTester tester) => tester
    .widget<RichText>(
      find.descendant(
        of: find.text(_serverError),
        matching: find.byType(RichText),
      ),
    )
    .text
    .style
    ?.color;

/// Waits until the field is built. The localizations load first, so the first
/// frames can show nothing.
Future<void> _pumpUntilBuilt(WidgetTester tester) async {
  for (var i = 0; i < 20 && find.byKey(_belowKey).evaluate().isEmpty; i++) {
    await tester.pump();
  }
  expect(find.byKey(_belowKey), findsOneWidget);
}

void main() {
  testWidgets('dropdown error text starts at the field left edge', (
    tester,
  ) async {
    await tester.pumpWidget(
      const _SelectionHost(kind: _Kind.dropdown, externalError: _serverError),
    );
    await _pumpUntilBuilt(tester);
    await tester.pumpAndSettle();

    expect(find.text(_serverError), findsOneWidget);
    final fieldLeft = tester.getTopLeft(find.byType(InputDecorator).first).dx;
    final errorLeft = tester.getTopLeft(find.text(_serverError)).dx;
    expect(errorLeft - fieldLeft, closeTo(0, 0.5));
  });

  testWidgets(
    'dropdown error moves the next field by 20 dp, and back when cleared',
    (tester) async {
      await tester.pumpWidget(const _SelectionHost(kind: _Kind.dropdown));
      await _pumpUntilBuilt(tester);
      await tester.pumpAndSettle();
      final base = _belowTop(tester);

      _host(tester).setExternalError(_serverError);
      await tester.pumpAndSettle();
      expect(find.text(_serverError), findsOneWidget);
      expect(_belowTop(tester) - base, closeTo(20, 0.01));

      _host(tester).setExternalError(null);
      await tester.pumpAndSettle();
      expect(find.text(_serverError), findsNothing);
      expect(_belowTop(tester), closeTo(base, 0.01));
    },
  );

  testWidgets('dropdown error draws its border and text in the error color', (
    tester,
  ) async {
    await tester.pumpWidget(const _SelectionHost(kind: _Kind.dropdown));
    await _pumpUntilBuilt(tester);
    await tester.pumpAndSettle();
    final errorColor = Theme.of(
      tester.element(find.byType(_SelectionHost)),
    ).colorScheme.error;
    expect(_outlineColor(tester), isNot(errorColor));

    _host(tester).setExternalError(_serverError);
    await tester.pumpAndSettle();
    expect(_outlineColor(tester), errorColor);
    expect(_errorTextColor(tester), errorColor);

    _host(tester).setExternalError(null);
    await tester.pumpAndSettle();
    expect(_outlineColor(tester), isNot(errorColor));
  });

  testWidgets(
    'filter dropdown error starts at the field left edge, reserves 20 dp and '
    'uses the error color',
    (tester) async {
      await tester.pumpWidget(const _SelectionHost(kind: _Kind.filterDropdown));
      await _pumpUntilBuilt(tester);
      await tester.pumpAndSettle();
      final base = _belowTop(tester);
      final errorColor = Theme.of(
        tester.element(find.byType(_SelectionHost)),
      ).colorScheme.error;

      _host(tester).setExternalError(_serverError);
      await tester.pumpAndSettle();
      final fieldLeft = tester.getTopLeft(find.byType(InputDecorator).first).dx;
      final errorLeft = tester.getTopLeft(find.text(_serverError)).dx;
      expect(errorLeft - fieldLeft, closeTo(0, 0.5));
      expect(_belowTop(tester) - base, closeTo(20, 0.01));
      expect(_outlineColor(tester), errorColor);
    },
  );

  testWidgets(
    'a long dropdown error stays on one line and keeps the 20 dp slot',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 800);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const _SelectionHost(kind: _Kind.dropdown));
      await _pumpUntilBuilt(tester);
      await tester.pumpAndSettle();
      final base = _belowTop(tester);

      _host(tester).setExternalError(_longError);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // One line of text (16 dp), so the slot stays 20 dp. A wrapped message
      // would be taller than one line.
      expect(tester.getSize(find.text(_longError)).height, lessThan(17));
      expect(_belowTop(tester) - base, closeTo(20, 0.01));
    },
  );

  for (final kind in _Kind.values) {
    testWidgets(
      '${kind.name} mounted with externalErrorText reserves the 20 dp slot on '
      'its first frame and does not jump later',
      (tester) async {
        await tester.pumpWidget(_SelectionHost(kind: kind));
        await _pumpUntilBuilt(tester);
        await tester.pumpAndSettle();
        final base = _belowTop(tester);

        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _SelectionHost(kind: kind, externalError: _serverError),
        );
        await _pumpUntilBuilt(tester);
        final firstFrame = _belowTop(tester);
        expect(firstFrame - base, closeTo(20, 0.01));

        await tester.pumpAndSettle();
        expect(find.text(_serverError), findsOneWidget);
        expect(_belowTop(tester), closeTo(firstFrame, 0.01));
      },
    );
  }
}
