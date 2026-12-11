part of '../form_fields_dropdown.dart';

extension _FormFieldsDropdownContentX<T> on _FormFieldsDropdownState<T> {
  Widget _buildDropdownContent(
    BuildContext context,
    FormFieldState<T> state,
    FormFieldsDropdown<T> widget,
  ) {
    void openFilterDialog(BuildContext context) {
      final l10n = FormFieldsLocalizations.of(context);
      final filterState = <String>[''];
      T? tempSelected = state.value;

      showDialog(
        context: context,
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              final filteredItems = widget.items.where((item) {
                final label = widget.itemLabelBuilder != null
                    ? widget.itemLabelBuilder!(item)
                    : item.toString().toBegin;
                return label.toLowerCase().contains(
                  filterState[0].toLowerCase(),
                );
              }).toList();

              return AlertDialog(
                title: Text(l10n.select(widget.label.toTitleCases)),
                content: SizedBox(
                  width: double.maxFinite,
                  height: MediaQuery.of(context).size.height * 0.6,
                  child: Column(
                    children: [
                      FormField<String>(
                        initialValue: filterState[0],
                        builder: (formFieldState) {
                          return TextField(
                            decoration: InputDecoration(
                              hintText:
                                  widget.filterHintText ?? l10n.searchHint,
                              prefixIcon: Icon(
                                Icons.search,
                                color: Theme.of(context).iconTheme.color,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  width: kFieldBorderWidth,
                                ),
                              ),
                            ),
                            onChanged: (value) {
                              setDialogState(() {
                                filterState[0] = value;
                                formFieldState.didChange(value);
                              });
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.builder(
                          itemCount: filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = filteredItems[index];
                            final isSelected = tempSelected == item;

                            final txt =
                                widget.selectedItemTextColor ??
                                widget.textStyle?.color ??
                                Theme.of(context).colorScheme.primary;
                            final bg =
                                widget.selectedItemBackgroundColor ??
                                (txt.withValues(alpha: 0.12));

                            Widget titleContent;
                            if (widget.itemBuilder != null) {
                              titleContent = DefaultTextStyle(
                                style: TextStyle(
                                  color: isSelected
                                      ? (widget.selectedItemTextColor ??
                                            resolveTextColor(context))
                                      : resolveTextColor(context, muted: true),
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                                child: widget.itemBuilder!(item, isSelected),
                              );
                            } else {
                              titleContent = Text(
                                widget.itemLabelBuilder != null
                                    ? widget.itemLabelBuilder!(item)
                                    : item.toString().toBegin,
                              );
                            }

                            return ListTileTheme(
                              data: ListTileTheme.of(context).copyWith(
                                selectedTileColor: bg,
                                selectedColor: txt,
                              ),
                              child: ListTile(
                                title: titleContent,
                                selected: isSelected,
                                selectedTileColor: bg,
                                selectedColor: txt,
                                onTap: () {
                                  tempSelected = item;
                                  widget.onChanged?.call(item);
                                  state.didChange(item);
                                  state.validate();
                                  Navigator.pop(context);
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  SizedBox(
                    width: 92,
                    child: AppButton(
                      type: AppButtonType.outlined,
                      size: AppSize.small,
                      text: l10n.cancel,
                      useSafeArea: false,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              );
            },
          );
        },
      );
    }

    return StatefulBuilder(
      builder: (context, setStateDropdown) {
        final l10n = FormFieldsLocalizations.of(context);

        final baseDecoration = (widget.decoration ?? const InputDecoration())
            .applyDefaults(Theme.of(context).inputDecorationTheme)
            .copyWith(
              hintText:
                  widget.hintText ?? l10n.select(widget.label.toTitleCases),
              prefixIcon: widget.prefixIcon,
              suffixIcon: widget.suffixIcon,
            );

        final fillColor =
            widget.decoration?.fillColor ??
            widget.backgroundColor ??
            Theme.of(context).colorScheme.surfaceContainerHighest;

        // The error the field shows: its own error, else the external error
        // (known from the first build, before validation), else the required
        // message while the field has an error.
        final external = widget.externalErrorText;
        final shownError =
            (state.errorText != null && state.errorText!.isNotEmpty)
            ? state.errorText
            : (external != null && external.isNotEmpty)
            ? external
            : (state.hasError ? l10n.select(widget.label.toTitleCases) : null);
        final hasError = shownError != null;

        // The error line is not drawn by InputDecorator. InputDecorator starts it
        // at contentPadding + icon + inputGap, not at the field's left edge. It is
        // drawn below the field instead, in a 20 dp slot.
        final effectiveDecoration = baseDecoration.copyWith(
          filled: widget.filled,
          fillColor: widget.filled ? fillColor : null,
          border: _buildBorder(context, widget.borderType, isError: hasError),
          enabledBorder: _buildBorder(
            context,
            widget.borderType,
            isError: hasError,
          ),
          focusedBorder: _buildBorder(
            context,
            widget.borderType,
            isFocused: true,
            isError: hasError,
          ),
          errorBorder: _buildBorder(context, widget.borderType, isError: true),
          focusedErrorBorder: _buildBorder(
            context,
            widget.borderType,
            isError: true,
            isFocused: true,
          ),
        );

        // Same style as InputDecorator's error text (bodySmall in the error
        // color, with the decoration's errorStyle on top), so the line keeps its
        // size. Shown only while there is an error, so a field without one keeps
        // its layout.
        final theme = Theme.of(context);
        final errorStyle = (theme.textTheme.bodySmall ?? const TextStyle())
            .copyWith(color: theme.colorScheme.error)
            .merge(baseDecoration.errorStyle);
        final Widget? errorSlot = hasError
            // InputDecorator shows the error on one line, cut with an ellipsis,
            // unless errorMaxLines says otherwise. The slot keeps its 20 dp.
            ? DefaultTextStyle.merge(
                style: errorStyle,
                maxLines: baseDecoration.errorMaxLines ?? 1,
                overflow: TextOverflow.ellipsis,
                child: selectionErrorWidget(
                  hasError: true,
                  errorText: shownError,
                  fallbackMessage: shownError,
                  color: theme.colorScheme.error,
                  padding: const EdgeInsets.only(top: 4),
                ),
              )
            : null;

        // When filter is enabled, use dialog instead of dropdown
        if (widget.enableFilter && widget.enabled) {
          String currentValueText = '';
          if (state.value != null) {
            if (widget.itemLabelBuilder != null && state.value != null) {
              currentValueText = widget.itemLabelBuilder!(state.value as T);
            } else {
              currentValueText = state.value.toString().toBegin;
            }
          }

          final field = InkWell(
            onTap: (widget.readOnly || !widget.enabled)
                ? null
                : () => openFilterDialog(context),
            child: InputDecorator(
              decoration: effectiveDecoration,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      currentValueText.isEmpty
                          ? (widget.hintText ??
                                l10n.select(widget.label.toTitleCases))
                          : currentValueText,
                      style: TextStyle(
                        color: currentValueText.isEmpty
                            ? Theme.of(context).disabledColor
                            : (widget.textStyle?.color ??
                                  resolveTextColor(context)),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down,
                    color: Theme.of(context).iconTheme.color,
                  ),
                ],
              ),
            ),
          );
          return buildSelectionLayout(
            labelPosition: widget.labelPosition,
            label: buildSelectionLabel(
              context: context,
              label: widget.label,
              isRequired: widget.isRequired,
              hasError: false,
              textStyle: widget.textStyle,
            ),
            field: field,
            error: errorSlot,
            sideGap: 12,
            intrinsicLabel: false,
          );
        }

        // Regular dropdown without filter
        final filteredItems = widget.items;

        final dropdown = DropdownButtonFormField<T>(
          initialValue: state.value,
          // Lebar isi mengikuti kolom. Tanpa ini, label terpanjang bisa melampaui layar kecil.
          isExpanded: true,
          items: filteredItems
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(
                    widget.itemLabelBuilder != null
                        ? widget.itemLabelBuilder!(item)
                        : item.toString().toBegin,
                  ),
                ),
              )
              .toList(),
          onChanged: (widget.enabled && !widget.readOnly)
              ? (value) {
                  widget.onChanged?.call(value);
                  state.didChange(value);
                  // Validate immediately so externalErrorText is cleared when valid
                  state.validate();
                }
              : null,
          decoration: effectiveDecoration,
        );

        return buildSelectionLayout(
          labelPosition: widget.labelPosition,
          label: buildSelectionLabel(
            context: context,
            label: widget.label,
            isRequired: widget.isRequired,
            hasError: false,
          ),
          field: dropdown,
          error: errorSlot,
          sideGap: 12,
          intrinsicLabel: false,
        );
      },
    );
  }

  static InputBorder _buildBorder(
    BuildContext context,
    BorderType type, {
    bool isError = false,
    bool isFocused = false,
  }) {
    final theme = Theme.of(context);
    final normalColor = theme.dividerColor;
    final focusColor = theme.colorScheme.primary;
    final errorColor = theme.colorScheme.error;
    final color = isError ? errorColor : (isFocused ? focusColor : normalColor);
    return buildFieldBorder(type, color: color, isFocused: isFocused);
  }
}
