import 'package:flutter_test/flutter_test.dart';
import 'package:form_fields/src/buttons/app_button.dart';
import 'package:material_ui/material_ui.dart';

/// Colour the icon paints with: its own colour, or the IconTheme it sits in.
Color? _iconColorOf(WidgetTester tester, IconData icon) {
  final element = tester.element(find.byIcon(icon));
  return tester.widget<Icon>(find.byIcon(icon)).color ??
      IconTheme.of(element).color;
}

/// Colour the text paints with: the effective style of its RichText.
Color? _textColorOf(WidgetTester tester, String text) {
  final richText = tester.widget<RichText>(
    find.descendant(of: find.text(text), matching: find.byType(RichText)),
  );
  return richText.text.style?.color;
}

Future<void> _pump(WidgetTester tester, ThemeData theme, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

/// A plain Material button with an icon and a label. Its colours are the
/// Material defaults that AppButton must match.
Widget _referenceButton(AppButtonType type, VoidCallback? onPressed) {
  final content = Row(
    mainAxisSize: MainAxisSize.min,
    children: const [Icon(Icons.add), SizedBox(width: 8), Text('Go')],
  );
  return switch (type) {
    AppButtonType.filled => FilledButton(onPressed: onPressed, child: content),
    AppButtonType.filledTonal => FilledButton.tonal(
      onPressed: onPressed,
      child: content,
    ),
    AppButtonType.elevated => ElevatedButton(
      onPressed: onPressed,
      child: content,
    ),
    AppButtonType.outlined => OutlinedButton(
      onPressed: onPressed,
      child: content,
    ),
    AppButtonType.text => TextButton(onPressed: onPressed, child: content),
    _ => throw ArgumentError.value(type, 'type', 'no Material reference'),
  };
}

void main() {
  group('AppButton filled icon and text colour', () {
    testWidgets('default theme: enabled icon and text are onPrimary', (
      tester,
    ) async {
      await _pump(
        tester,
        ThemeData(),
        AppButton(
          type: AppButtonType.filled,
          text: 'Simpan',
          icon: const Icon(Icons.save),
          onPressed: () {},
        ),
      );
      final onPrimary = Theme.of(
        tester.element(find.byType(Scaffold)),
      ).colorScheme.onPrimary;

      expect(_iconColorOf(tester, Icons.save), onPrimary);
      expect(_textColorOf(tester, 'Simpan'), onPrimary);
    });

    testWidgets('dark theme: enabled icon and text are onPrimary', (
      tester,
    ) async {
      final theme = ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      );
      await _pump(
        tester,
        theme,
        AppButton(
          type: AppButtonType.filled,
          text: 'Simpan',
          icon: const Icon(Icons.save),
          onPressed: () {},
        ),
      );

      expect(_iconColorOf(tester, Icons.save), theme.colorScheme.onPrimary);
      expect(_textColorOf(tester, 'Simpan'), theme.colorScheme.onPrimary);
    });

    testWidgets(
      'theme foregroundColor onPrimary: enabled icon and text are onPrimary',
      (tester) async {
        final scheme = ColorScheme.fromSeed(seedColor: Colors.indigo);
        final theme = ThemeData(
          colorScheme: scheme,
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(foregroundColor: scheme.onPrimary),
          ),
        );
        await _pump(
          tester,
          theme,
          AppButton(
            type: AppButtonType.filled,
            text: 'Simpan',
            icon: const Icon(Icons.save),
            onPressed: () {},
          ),
        );

        expect(_iconColorOf(tester, Icons.save), scheme.onPrimary);
        expect(_textColorOf(tester, 'Simpan'), scheme.onPrimary);
      },
    );

    testWidgets(
      'theme foregroundColor onPrimary: disabled icon and text use the '
      'Material disabled colour, not onPrimary',
      (tester) async {
        final scheme = ColorScheme.fromSeed(seedColor: Colors.indigo);
        final theme = ThemeData(
          colorScheme: scheme,
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(foregroundColor: scheme.onPrimary),
          ),
        );
        await _pump(
          tester,
          theme,
          AppButton(
            type: AppButtonType.filled,
            text: 'Simpan',
            icon: const Icon(Icons.save),
            onPressed: null,
          ),
        );
        // Material 3 disabled color: onSurface at 38% (withOpacity rounds alpha
        // to 8 bits, so this matches it exactly).
        final disabled = scheme.onSurface.withAlpha((255.0 * 0.38).round());

        expect(_iconColorOf(tester, Icons.save), disabled);
        expect(_textColorOf(tester, 'Simpan'), disabled);
        expect(disabled, isNot(scheme.onPrimary));
      },
    );

    testWidgets('without an icon, text colour matches the plain Material '
        'button (enabled and disabled)', (tester) async {
      for (final onPressed in <VoidCallback?>[() {}, null]) {
        await _pump(
          tester,
          ThemeData(),
          AppButton(
            type: AppButtonType.filled,
            text: 'Simpan',
            onPressed: onPressed,
          ),
        );
        final appText = _textColorOf(tester, 'Simpan');

        await _pump(
          tester,
          ThemeData(),
          FilledButton(onPressed: onPressed, child: const Text('Simpan')),
        );
        expect(appText, _textColorOf(tester, 'Simpan'));
      }
    });
  });

  group('AppButton matches the Material default for each type', () {
    for (final type in [
      AppButtonType.filled,
      AppButtonType.filledTonal,
      AppButtonType.elevated,
      AppButtonType.outlined,
      AppButtonType.text,
    ]) {
      for (final enabled in [true, false]) {
        testWidgets(
          '${type.name} ${enabled ? 'enabled' : 'disabled'}: icon and text '
          'match the plain Material button',
          (tester) async {
            final onPressed = enabled ? () {} : null;

            await _pump(
              tester,
              ThemeData(),
              AppButton(
                type: type,
                text: 'Go',
                icon: const Icon(Icons.add),
                onPressed: onPressed,
              ),
            );
            final appIcon = _iconColorOf(tester, Icons.add);
            final appText = _textColorOf(tester, 'Go');

            await _pump(tester, ThemeData(), _referenceButton(type, onPressed));
            expect(appIcon, _iconColorOf(tester, Icons.add));
            expect(appText, _textColorOf(tester, 'Go'));
          },
        );
      }
    }

    testWidgets('fab: icon matches the plain FloatingActionButton (enabled and '
        'disabled)', (tester) async {
      for (final onPressed in <VoidCallback?>[() {}, null]) {
        await _pump(
          tester,
          ThemeData(),
          AppButton(
            type: AppButtonType.fab,
            icon: const Icon(Icons.add),
            onPressed: onPressed,
          ),
        );
        final appIcon = _iconColorOf(tester, Icons.add);

        await _pump(
          tester,
          ThemeData(),
          FloatingActionButton(
            onPressed: onPressed,
            child: const Icon(Icons.add),
          ),
        );
        expect(appIcon, _iconColorOf(tester, Icons.add));
      }
    });

    testWidgets('extendedFab: icon and label match the plain extended FAB '
        '(enabled and disabled)', (tester) async {
      for (final onPressed in <VoidCallback?>[() {}, null]) {
        await _pump(
          tester,
          ThemeData(),
          AppButton(
            type: AppButtonType.extendedFab,
            text: 'Go',
            icon: const Icon(Icons.add),
            onPressed: onPressed,
          ),
        );
        final appIcon = _iconColorOf(tester, Icons.add);
        final appText = _textColorOf(tester, 'Go');

        await _pump(
          tester,
          ThemeData(),
          FloatingActionButton.extended(
            onPressed: onPressed,
            icon: const Icon(Icons.add),
            label: const Text('Go'),
          ),
        );
        expect(appIcon, _iconColorOf(tester, Icons.add));
        expect(appText, _textColorOf(tester, 'Go'));
      }
    });
  });
}
