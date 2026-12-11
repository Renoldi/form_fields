part of '../form_fields_dropdown_multi.dart';

/// Builds the selection field UI for the current [FormField] state.
extension _FormFieldsDropdownMultiFieldX<T>
    on _FormFieldsDropdownMultiState<T> {
  Widget _buildMultiField(
    BuildContext context,
    FormFieldState<List<T>> state,
    FormFieldsLocalizations l10n,
  ) {
    final selectedItems = state.value ?? [];

    void openDialog(BuildContext context) {
      final dialogL10n = FormFieldsLocalizations.of(context);
      final tempSelected = selectedItems.toSet();

      showDialog(
        context: context,
        builder: (context) {
          final filterState = <String>[''];

          return StatefulBuilder(
            builder: (context, setDialogState) {
              final filteredItems = widget.enableFilter
                  ? widget.items.where((item) {
                      final label = widget.itemLabelBuilder != null
                          ? widget.itemLabelBuilder!(item)
                          : item.toString().toBegin;
                      return label.toLowerCase().contains(
                        filterState[0].toLowerCase(),
                      );
                    }).toList()
                  : widget.items;

              return AlertDialog(
                title: Text(dialogL10n.select(widget.label.toTitleCases)),
                content: SizedBox(
                  width: double.maxFinite,
                  height: MediaQuery.of(context).size.height * 0.6,
                  child: Column(
                    children: [
                      if (widget.enableFilter)
                        Column(
                          children: [
                            FormField<String>(
                              initialValue: filterState[0],
                              builder: (formFieldState) {
                                return TextFormField(
                                  decoration: InputDecoration(
                                    hintText:
                                        widget.filterHintText ??
                                        dialogL10n.searchHint,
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
                          ],
                        ),
                      Expanded(
                        child: ListView.builder(
                          itemCount: filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = filteredItems[index];
                            final isSelected = tempSelected.contains(item);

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
                              child: CheckboxListTile(
                                title: titleContent,
                                value: isSelected,
                                selected: isSelected,
                                onChanged: (checked) {
                                  setDialogState(() {
                                    if (checked == true) {
                                      if (widget.maxSelections == null ||
                                          tempSelected.length <
                                              widget.maxSelections!) {
                                        tempSelected.add(item);
                                      }
                                    } else {
                                      tempSelected.remove(item);
                                    }
                                  });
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
                      text: dialogL10n.cancel,
                      useSafeArea: false,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  SizedBox(
                    width: 92,
                    child: AppButton(
                      type: AppButtonType.filled,
                      size: AppSize.small,
                      text: dialogL10n.get('ok'),
                      useSafeArea: false,
                      onPressed: () {
                        final updated = tempSelected.toList();
                        widget.onChanged(updated);
                        state.didChange(updated);
                        // Re-validate so externalErrorText clears when selection is valid
                        state.validate();
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      );
    }

    // The external error counts from the first build, before validation, so the
    // error space is reserved on mount.
    final external = widget.externalErrorText;
    final shownError = (state.errorText != null && state.errorText!.isNotEmpty)
        ? state.errorText
        : (external != null && external.isNotEmpty)
        ? external
        : (state.hasError
              ? l10n.selectAtLeastOne(widget.label.toTitleCases)
              : null);

    final border = _buildBorder(
      context,
      widget.borderType,
      isError: shownError != null,
    );

    final baseDecoration = InputDecoration(
      hintText: widget.hintText ?? l10n.select(widget.label.toTitleCases),
      errorText: shownError,
      border: border,
      enabledBorder: border,
      focusedBorder: _buildBorder(context, widget.borderType, isFocused: true),
    ).applyDefaults(Theme.of(context).inputDecorationTheme);

    final fillColor =
        widget.backgroundColor ??
        Theme.of(context).colorScheme.surfaceContainerHighest;

    final field = InkWell(
      onTap: widget.readOnly ? null : () => openDialog(state.context),
      child: InputDecorator(
        decoration: baseDecoration.copyWith(
          filled: widget.filled,
          fillColor: widget.filled ? fillColor : null,
        ),
        child: selectedItems.isEmpty
            ? Text(
                widget.hintText ?? l10n.select(widget.label.toTitleCases),
                style: TextStyle(
                  color: widget.textStyle?.color != null
                      ? widget.textStyle!.color!.withValues(alpha: 0.7)
                      : resolveTextColor(context, muted: true),
                ),
              )
            : Wrap(
                spacing: 8,
                runSpacing: 8,
                children: selectedItems.map((item) {
                  return Chip(
                    label: Text(
                      widget.itemLabelBuilder != null
                          ? widget.itemLabelBuilder!(item)
                          : item.toString().toBegin,
                      style: TextStyle(
                        color:
                            widget.chipTextColor ??
                            (widget.textStyle?.color ??
                                Theme.of(context).colorScheme.onPrimary),
                        fontSize: 12,
                      ),
                    ),
                    backgroundColor:
                        widget.chipBackgroundColor ??
                        (widget.chipBackgroundColor ??
                            (widget.textStyle?.color ??
                                resolveActiveColor(context, null))),
                    deleteIconColor:
                        widget.chipDeleteIconColor ??
                        Theme.of(context).colorScheme.onPrimary,
                    onDeleted: () {
                      final updated = List<T>.from(selectedItems)..remove(item);
                      widget.onChanged(updated);
                      state.didChange(updated);
                      // Validate after deletion
                      state.validate();
                    },
                  );
                }).toList(),
              ),
      ),
    );

    final theme = Theme.of(context);
    final labelWidget = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: widget.label.toTitleCases,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: resolveTextColor(context),
            ),
          ),
          if (widget.isRequired)
            TextSpan(
              text: ' *',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.error,
              ),
            ),
        ],
      ),
    );

    Widget itemCountWidget = widget.showItemCount
        ? Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${selectedItems.length} of ${widget.items.length} selected',
              style: TextStyle(
                fontSize: 11,
                color: resolveTextColor(context, muted: true),
              ),
            ),
          )
        : const SizedBox.shrink();

    return buildSelectionLayout(
      labelPosition: widget.labelPosition,
      label: labelWidget,
      field: field,
      error: itemCountWidget,
      errorWhenBordered: false,
    );
  }
}
