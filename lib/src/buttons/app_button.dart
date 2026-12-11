import 'package:form_fields/form_fields.dart';
import 'package:form_fields/src/utilities/theme_helpers.dart';
import 'package:material_ui/material_ui.dart';

/// A flexible, theme-aware button wrapper used across the app.
///
/// Usage notes:
/// - By default `AppButton` wraps its content with a `SafeArea` to avoid
///   overlapping system UI (status bar, notches) when used in full-screen
///   layouts. This is appropriate for most on-screen buttons.
/// - When placing buttons inside platform dialogs (e.g. `AlertDialog`)
///   the dialog already manages insets and intrinsic sizing. In those
///   cases `SafeArea` can cause layout conflicts. Set `useSafeArea: false`
///   for dialog actions and control sizing from the caller (for example
///   by wrapping the `AppButton` in a `SizedBox`).
///
/// Example (dialog action):
/// ```dart
/// SizedBox(
///   width: 96,
///   child: AppButton(
///     useSafeArea: false,
///     size: AppSize.small,
///     text: 'OK',
///     onPressed: () => Navigator.pop(context),
///   ),
/// )
/// ```
class AppButton<T> extends StatelessWidget {
  final AppButtonType type;
  final AppSize size;
  final String? text;
  final Widget? child;
  final Widget? icon;
  final VoidCallback? onPressed;
  final T? value;
  final ValueChanged<T?>? onPressedWithValue;
  final bool isLoading;
  final ButtonStyle? style;

  /// Custom sizing when [size] is [AppSize.custom].
  final double? customHeight;
  final double? customHorizontalPadding;
  final double? customIconSize;
  final double? customSpinnerSize;

  /// Wrap with [AppButtonLayout] to automatically handle safe area and keyboard.
  final bool withLayout;
  final EdgeInsetsGeometry? margin;
  final double horizontalPadding;
  final double topPadding;
  final bool respectSafeArea;
  final bool avoidKeyboard;

  /// When true (default) the button is wrapped with `SafeArea` to avoid
  /// system insets. Set to false when the parent (like an `AlertDialog`)
  /// already manages layout/insets and you need full control over sizing.
  final bool useSafeArea;

  /// Optional hero tag to pass to underlying FABs. Set to `null` to disable
  /// the Hero transition or to a unique value to avoid conflicts when
  /// multiple FABs exist in the same route subtree.
  final Object? heroTag;

  const AppButton({
    super.key,
    this.onPressed,
    this.value,
    this.onPressedWithValue,
    this.type = AppButtonType.filled,
    this.size = AppSize.medium,
    this.text,
    this.child,
    this.icon,
    this.isLoading = false,
    this.style,
    this.customHeight,
    this.customHorizontalPadding,
    this.customIconSize,
    this.customSpinnerSize,
    this.withLayout = false,
    this.margin,
    this.horizontalPadding = 16,
    this.topPadding = 12,
    this.respectSafeArea = true,
    this.avoidKeyboard = true,
    this.useSafeArea = true,
    this.heroTag,
  }) : assert(
         text != null || child != null || icon != null,
         'Provide at least one of text, child, or icon.',
       );

  @override
  Widget build(BuildContext context) {
    final button = _buildButton(context);

    if (withLayout) {
      return AppButtonLayout(
        margin: margin,
        horizontalPadding: horizontalPadding,
        topPadding: topPadding,
        respectSafeArea: respectSafeArea,
        avoidKeyboard: avoidKeyboard,
        child: button,
      );
    }
    // Optionally wrap with SafeArea if not already handled
    return useSafeArea ? SafeArea(child: button) : button;
  }

  Widget _buildButton(BuildContext context) {
    final loadingTheme =
        Theme.of(context).extension<AppLoadingThemeData>() ??
        const AppLoadingThemeData.fallback();
    final isIcon = type == AppButtonType.icon;
    final isFab = type == AppButtonType.fab;
    final isExtendedFab = type == AppButtonType.extendedFab;
    final childWidget = AppButtonContent(
      type: type,
      size: size,
      isLoading: isLoading,
      icon: icon,
      text: text.toBegin,
      customSpinnerSize: customSpinnerSize,
      child: child,
    );

    final effectiveOnPressed = _effectiveOnPressed;
    // A button is disabled when it has no onPressed (this includes loading).
    // Colors must be resolved with WidgetState.disabled in that case; an empty
    // state set would read a disabled button as enabled.
    final isDisabled = effectiveOnPressed == null;
    final states = <WidgetState>{if (isDisabled) WidgetState.disabled};
    // Ambil theme extension jika ada
    final theme = Theme.of(context).extension<AppButtonThemeData>();

    ButtonStyle? themedStyle;
    Color? fabBgColor;
    if (theme != null) {
      switch (type) {
        case AppButtonType.filled:
          themedStyle = theme.filledStyle;
          break;
        case AppButtonType.filledTonal:
          themedStyle = theme.filledTonalStyle;
          break;
        case AppButtonType.elevated:
          themedStyle = theme.elevatedStyle;
          break;
        case AppButtonType.outlined:
          themedStyle = theme.outlinedStyle;
          break;
        case AppButtonType.text:
          themedStyle = theme.textStyle;
          break;
        case AppButtonType.icon:
          themedStyle = theme.iconStyle;
          break;
        case AppButtonType.fab:
          themedStyle = theme.fabStyle;
          fabBgColor = theme.fabBackgroundColor;
          break;
        case AppButtonType.extendedFab:
          themedStyle = theme.extendedFabStyle;
          fabBgColor = theme.fabBackgroundColor;
          break;
      }
    }
    // Resolve styles from multiple sources with this precedence (low->high):
    // 1) Framework `ThemeData` button themes (e.g. Filled/Elevated/Text/Outlined)
    // 2) Our `AppButtonThemeData` extension (`themedStyle`) if present
    // 3) Caller-provided `style` (highest priority)
    ButtonStyle? themeDataStyle;
    final themeData = Theme.of(context);
    switch (type) {
      case AppButtonType.filled:
      case AppButtonType.filledTonal:
        themeDataStyle = themeData.filledButtonTheme.style;
        break;
      case AppButtonType.elevated:
        themeDataStyle = themeData.elevatedButtonTheme.style;
        break;
      case AppButtonType.outlined:
        themeDataStyle = themeData.outlinedButtonTheme.style;
        break;
      case AppButtonType.text:
        themeDataStyle = themeData.textButtonTheme.style;
        break;
      default:
        themeDataStyle = null;
    }

    // Resolve merged ButtonStyle with precedence: ThemeData <- extension <- caller
    final mergedStyle = resolveButtonStyle(
      context,
      themeStyle: themeDataStyle,
      extensionStyle: themedStyle,
      callerStyle: style,
    );

    // If the caller provided a `textStyle` with an explicit color but did
    // not provide `foregroundColor`, prefer the `textStyle` color for the
    // button foreground so callers who set `textStyle(color: ...)` see that
    // color applied (Flutter buttons use `foregroundColor` to color text
    // and icons, which can otherwise override `textStyle.color`). The color
    // is read per state, so a state-dependent `textStyle` still works.
    ButtonStyle? effectiveMergedStyle = mergedStyle;
    final textStyleProperty = mergedStyle.textStyle;
    final callerHasForeground = style?.foregroundColor != null;
    if (textStyleProperty?.resolve(states)?.color != null &&
        style != null &&
        !callerHasForeground) {
      effectiveMergedStyle = mergedStyle.copyWith(
        foregroundColor: WidgetStateProperty.resolveWith<Color?>(
          (s) => textStyleProperty?.resolve(s)?.color,
        ),
      );
    }

    // Colors for the label and icon. Only a color set by the caller or the
    // theme is applied here. Otherwise the Material button's own IconTheme and
    // DefaultTextStyle stay in effect, and they are resolved with the real
    // states. (The icon used to fall back to the outer IconTheme, which
    // painted it a different color from the label.)
    //
    // Material's disabled color (onSurface at 38%) is the same for every
    // Material button type. Its Material 3 defaults use withOpacity(0.38),
    // which rounds alpha to 8 bits; withAlpha gives the same value without the
    // deprecated API.
    final disabledColor = Theme.of(
      context,
    ).colorScheme.onSurface.withAlpha((255.0 * 0.38).round());
    final isMaterialButton = !isIcon && !isFab && !isExtendedFab;
    final materialDisabledColor = isMaterialButton && isDisabled
        ? disabledColor
        : null;
    final resolvedForeground = _resolveColor(
      effectiveMergedStyle.foregroundColor,
      states,
    );
    final resolvedIconColor =
        _resolveColor(effectiveMergedStyle.iconColor, states) ??
        resolvedForeground;

    // Ensure icons inside non-icon buttons receive the button's foreground
    // color (e.g. white on filled buttons). Also apply a DefaultTextStyle
    // merge so plain `Text` widgets inside `AppButtonContent` pick up the
    // resolved foreground color, including caller `textStyle.color`.
    // `merge` keeps the Material color whenever a value here is null.
    final themedChild = DefaultTextStyle.merge(
      style: TextStyle(color: resolvedForeground ?? materialDisabledColor),
      child: IconTheme.merge(
        data: IconThemeData(color: resolvedIconColor ?? materialDisabledColor),
        child: childWidget,
      ),
    );

    if (isIcon) {
      final double iconSize = _iconSizeBySize;

      // Resolve explicit colors and side from the merged style so callers
      // can set `backgroundColor`, `iconColor`, `foregroundColor`, or
      // `side` for borders.
      // Prefer explicit caller-provided `style` values first, then
      // fall back to the merged/effective style and finally theme values.
      final resolvedBg =
          style?.backgroundColor?.resolve(<WidgetState>{}) ??
          effectiveMergedStyle.backgroundColor?.resolve(<WidgetState>{});
      // This branch draws no Material button, so an enabled icon keeps the
      // IconTheme color. A disabled icon uses Material's disabled color.
      final resolvedIcon =
          _resolveColor(style?.iconColor, states) ??
          _resolveColor(style?.foregroundColor, states) ??
          _resolveColor(effectiveMergedStyle.iconColor, states) ??
          _resolveColor(effectiveMergedStyle.foregroundColor, states) ??
          (isDisabled ? disabledColor : null) ??
          IconTheme.of(context).color;
      final resolvedSide = _atMinimumWidth(
        style?.side?.resolve(<WidgetState>{}) ??
            effectiveMergedStyle.side?.resolve(<WidgetState>{}),
      );

      // Merge base button style and ensure a square fixed size matching
      // our configured height so icon-only buttons align with fields.
      final height = _heightBySize;
      _buttonStyle()
          .merge(effectiveMergedStyle)
          .merge(
            ButtonStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.zero),
              fixedSize: WidgetStatePropertyAll(Size(height, height)),
              backgroundColor: resolvedBg != null
                  ? WidgetStatePropertyAll(resolvedBg)
                  : null,
              foregroundColor: WidgetStatePropertyAll(resolvedIcon),
              side: resolvedSide != null
                  ? WidgetStatePropertyAll(resolvedSide)
                  : null,
            ),
          );

      // Use an Ink + InkWell wrapper so background color and border are
      // visible even when platform button styles interfere. This preserves
      // Material ink splashes and taps while guaranteeing the decoration.
      final resolvedShape = effectiveMergedStyle.shape?.resolve(
        <WidgetState>{},
      );
      BorderRadius? borderRadius;
      if (resolvedShape is RoundedRectangleBorder) {
        borderRadius = resolvedShape.borderRadius.resolve(TextDirection.ltr);
      }
      final shapeForDecoration = RoundedRectangleBorder(
        borderRadius: borderRadius ?? BorderRadius.circular(8),
        side: resolvedSide ?? BorderSide.none,
      );

      return Center(
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: ShapeDecoration(
              color: resolvedBg ?? Colors.transparent,
              shape: shapeForDecoration,
            ),
            child: InkWell(
              onTap: effectiveOnPressed,
              customBorder: shapeForDecoration,
              child: SizedBox(
                width: height,
                height: height,
                child: Center(
                  child: IconTheme(
                    data: IconThemeData(size: iconSize, color: resolvedIcon),
                    child: icon ?? childWidget,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (isFab) {
      final fabChild = isLoading
          ? SizedBox(
              width: _iconSizeBySize,
              height: _iconSizeBySize,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: loadingTheme.indicatorColor,
                backgroundColor: loadingTheme.trackColor,
              ),
            )
          : (icon ?? const Icon(Icons.add));

      // Resolve FAB colors by merging (low->high): ThemeData.floatingActionButtonTheme
      // -> AppButtonThemeData extension -> caller `style` (ButtonStyle).
      final floatingFabTheme = Theme.of(context).floatingActionButtonTheme;
      Color? resolvedFabBg = floatingFabTheme.backgroundColor;

      // extension-provided background (from earlier `fabBgColor`)
      if (fabBgColor != null) resolvedFabBg = fabBgColor;

      // allow caller ButtonStyle to override when present
      final styleBg = effectiveMergedStyle.backgroundColor?.resolve(
        <WidgetState>{},
      );
      if (styleBg != null) resolvedFabBg = styleBg;

      // The foreground goes to the FloatingActionButton, which applies it to
      // the icon. When it is null, the FAB uses its Material default.
      final resolvedFabFg =
          _resolveColor(effectiveMergedStyle.foregroundColor, states) ??
          floatingFabTheme.foregroundColor;

      final iconWidget = IconTheme.merge(
        data: IconThemeData(size: _iconSizeBySize),
        child: fabChild,
      );

      switch (size) {
        case AppSize.small:
          return FloatingActionButton.small(
            onPressed: effectiveOnPressed,
            heroTag: heroTag,
            backgroundColor: resolvedFabBg,
            foregroundColor: resolvedFabFg,
            child: iconWidget,
          );
        case AppSize.large:
          return FloatingActionButton.large(
            onPressed: effectiveOnPressed,
            heroTag: heroTag,
            backgroundColor: resolvedFabBg,
            foregroundColor: resolvedFabFg,
            child: iconWidget,
          );
        case AppSize.medium:
        case AppSize.custom:
          return FloatingActionButton(
            onPressed: effectiveOnPressed,
            heroTag: heroTag,
            backgroundColor: resolvedFabBg,
            foregroundColor: resolvedFabFg,
            child: iconWidget,
          );
      }
    }

    if (isExtendedFab) {
      // Resolve FAB colors similarly to the regular FAB branch.
      final floatingFabTheme = Theme.of(context).floatingActionButtonTheme;
      Color? resolvedFabBgExt = floatingFabTheme.backgroundColor;
      if (fabBgColor != null) resolvedFabBgExt = fabBgColor;
      final styleBgExt = effectiveMergedStyle.backgroundColor?.resolve(
        <WidgetState>{},
      );
      if (styleBgExt != null) resolvedFabBgExt = styleBgExt;

      // The foreground goes to the FloatingActionButton, which applies it to
      // the icon and the label. When it is null, the FAB uses its Material
      // default.
      final resolvedFabFgExt =
          _resolveColor(effectiveMergedStyle.foregroundColor, states) ??
          floatingFabTheme.foregroundColor;

      return FloatingActionButton.extended(
        onPressed: effectiveOnPressed,
        heroTag: heroTag,
        icon: icon,
        label: child ?? Text((text ?? 'Action').toTitleCases),
        backgroundColor: resolvedFabBgExt,
        foregroundColor: resolvedFabFgExt,
      );
    }

    // Keep the outline visible in every state. Material paints the disabled
    // side of an outlined button very faintly, so the border looked gone
    // whenever the button was loading or had no onPressed.
    final borderStyle = _withVisibleBorder(
      effectiveMergedStyle,
      Theme.of(context).colorScheme,
    );

    final button = switch (type) {
      AppButtonType.filled => FilledButton(
        onPressed: effectiveOnPressed,
        style: _buttonStyle().merge(borderStyle),
        child: themedChild,
      ),
      AppButtonType.filledTonal => FilledButton.tonal(
        onPressed: effectiveOnPressed,
        style: _buttonStyle().merge(borderStyle),
        child: themedChild,
      ),
      AppButtonType.elevated => ElevatedButton(
        onPressed: effectiveOnPressed,
        style: _buttonStyle().merge(borderStyle),
        child: themedChild,
      ),
      AppButtonType.outlined => OutlinedButton(
        onPressed: effectiveOnPressed,
        style: _buttonStyle().merge(borderStyle),
        child: themedChild,
      ),
      AppButtonType.text => TextButton(
        onPressed: effectiveOnPressed,
        style: _buttonStyle().merge(borderStyle),
        child: themedChild,
      ),
      AppButtonType.icon => const SizedBox.shrink(),
      AppButtonType.fab => const SizedBox.shrink(),
      AppButtonType.extendedFab => const SizedBox.shrink(),
    };

    return button;
  }

  /// Returns [style] with a side that stays visible when the button is
  /// disabled (`isLoading`, or no `onPressed`), and at least
  /// [kOutlinedButtonBorderWidth] wide.
  ///
  /// The disabled state reuses the enabled-state side. When no side is set
  /// on an outlined button, the fallback is `colorScheme.outline`.
  ButtonStyle _withVisibleBorder(ButtonStyle style, ColorScheme scheme) {
    final callerSide = style.side;
    final fallback = type == AppButtonType.outlined
        ? BorderSide(
            color: scheme.outline,
            width: kOutlinedButtonBorderWidth,
          )
        : null;
    if (callerSide == null && fallback == null) return style;

    final enabledSide = _atMinimumWidth(
      callerSide != null ? callerSide.resolve(<WidgetState>{}) : fallback,
    );
    return style.copyWith(
      side: WidgetStateProperty.resolveWith<BorderSide?>((states) {
        if (states.contains(WidgetState.disabled)) return enabledSide;
        return _atMinimumWidth(
          callerSide != null ? callerSide.resolve(states) : fallback,
        );
      }),
    );
  }

  /// Resolves the color [property] for [states].
  ///
  /// While the button is disabled, a color that is the same as its enabled
  /// color counts as not set. This stops a static color from a theme or the
  /// caller (for example `foregroundColor: scheme.onPrimary`) from painting a
  /// disabled button. The Material disabled color is used instead.
  static Color? _resolveColor(
    WidgetStateProperty<Color?>? property,
    Set<WidgetState> states,
  ) {
    if (property == null) return null;
    final color = property.resolve(states);
    if (states.isEmpty) return color;
    if (color == property.resolve(const <WidgetState>{})) return null;
    return color;
  }

  /// Widens [side] to [kOutlinedButtonBorderWidth] when it is thinner. A side
  /// with no line (`BorderStyle.none` or width 0) stays hidden.
  static BorderSide? _atMinimumWidth(BorderSide? side) {
    if (side == null) return null;
    if (side.style == BorderStyle.none || side.width <= 0) return side;
    if (side.width >= kOutlinedButtonBorderWidth) return side;
    return side.copyWith(width: kOutlinedButtonBorderWidth);
  }

  VoidCallback? get _effectiveOnPressed {
    if (isLoading) return null;
    if (onPressedWithValue != null) {
      return () => onPressedWithValue!(value);
    }
    return onPressed;
  }

  ButtonStyle _buttonStyle() {
    final height = _heightBySize;
    final horizontalPadding = _horizontalPaddingBySize;

    return ButtonStyle(
      // Keep a fixed minimum height but do not force infinite width in
      // unbounded parents like Row.
      minimumSize: WidgetStatePropertyAll(Size(0, height)),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: horizontalPadding),
      ),
    );
  }

  double get _heightBySize {
    switch (size) {
      case AppSize.small:
        return kFieldHeightSmall;
      case AppSize.medium:
        return kFieldHeightMedium;
      case AppSize.large:
        return kFieldHeightLarge;
      case AppSize.custom:
        return customHeight ?? kFieldHeightDefault;
    }
  }

  double get _horizontalPaddingBySize {
    switch (size) {
      case AppSize.small:
        return 12;
      case AppSize.medium:
        return 16;
      case AppSize.large:
        return 20;
      case AppSize.custom:
        return customHorizontalPadding ?? 16;
    }
  }

  double get _iconSizeBySize {
    switch (size) {
      case AppSize.small:
        return 18;
      case AppSize.medium:
        return 20;
      case AppSize.large:
        return 24;
      case AppSize.custom:
        return customIconSize ?? 20;
    }
  }
}

/// Defines the visual variant of [AppButton].
enum AppButtonType {
  filled,
  filledTonal,
  elevated,
  outlined,
  text,
  icon,
  fab,
  extendedFab,
}

/// Backwards-compatible enum used across the codebase for button sizes.
enum AppSize { small, medium, large, custom }

/// Minimum border width for any side [AppButton] draws, whether it comes from
/// the caller, the theme, or the default outline. Same as the field frame.
const double kOutlinedButtonBorderWidth = kFieldBorderWidth;

// Centralized size constants so multiple widgets can share the same values.
const double kFieldHeightSmall = 40.0;
const double kFieldHeightMedium = 48.0;
const double kFieldHeightLarge = 56.0;
const double kFieldHeightDefault = kFieldHeightMedium;
