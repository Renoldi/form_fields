import 'package:material_ui/material_ui.dart';

import 'enums.dart';

/// Frame width for field outlines, underlines and list-tile borders.
///
/// A line thinner than 2 px can land on a half-pixel position and be drawn
/// across two device rows, which makes it fade on 1x screens. At 2 px at least
/// one row is always fully covered, so frames never disappear.
const double kFieldBorderWidth = 2.0;

/// Frame width for a focused or error field.
const double kFieldFocusedBorderWidth = 2.5;

/// Outline or underline border for a field. Uses [kFieldBorderWidth], or
/// [kFieldFocusedBorderWidth] when [isFocused] is true.
InputBorder buildFieldBorder(
  BorderType type, {
  required Color color,
  bool isFocused = false,
  double radius = 8,
}) {
  final width = isFocused ? kFieldFocusedBorderWidth : kFieldBorderWidth;
  switch (type) {
    case BorderType.none:
      return InputBorder.none;
    case BorderType.underlineInputBorder:
      return UnderlineInputBorder(
        borderSide: BorderSide(color: color, width: width),
      );
    case BorderType.outlineInputBorder:
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide(color: color, width: width),
      );
  }
}

/// Utilities for resolving colors from Theme while allowing per-widget overrides.
Color resolveActiveColor(BuildContext context, Color? requested) {
  final theme = Theme.of(context);
  if (requested == null) return theme.colorScheme.primary;
  // If caller left the default Colors.blue, prefer theme primary
  if (requested == Colors.blue) return theme.colorScheme.primary;
  return requested;
}

Color resolveTextColor(BuildContext context,
    {Color? requested, bool muted = false}) {
  final theme = Theme.of(context);
  if (requested != null) return requested;
  if (muted) return theme.disabledColor;
  return theme.textTheme.bodyMedium?.color ?? Colors.black87;
}

Color resolveBorderColor(BuildContext context,
    {Color? requested, bool isError = false, bool focused = false}) {
  final theme = Theme.of(context);
  if (requested != null) return requested;
  if (isError) return theme.colorScheme.error;
  if (focused) return theme.colorScheme.primary;
  return theme.dividerColor;
}

/// Resolve a ButtonStyle using precedence:
/// 1. `themeStyle` (from ThemeData)
/// 2. `extensionStyle` (package/theme extension)
/// 3. `callerStyle` (explicit style passed by caller)
ButtonStyle resolveButtonStyle(BuildContext context,
    {ButtonStyle? themeStyle,
    ButtonStyle? extensionStyle,
    ButtonStyle? callerStyle}) {
  // Use an empty ButtonStyle as neutral base so merge works predictably.
  final base = themeStyle ?? const ButtonStyle();
  final merged = base.merge(extensionStyle).merge(callerStyle);
  return merged;
}
