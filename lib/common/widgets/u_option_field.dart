import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'u_display_size.dart';

class UOption<T> {
  const UOption({required this.value, required this.label, this.subtitle});

  final T value;
  final String label;
  final String? subtitle;
}

/// Theme-consistent single/multi selector. Searchable and multi-select choices
/// use a bottom-up modal sheet so the interaction is consistent on phones.
class UOptionField<T> extends StatefulWidget {
  const UOptionField({
    super.key,
    required this.options,
    this.value,
    this.selectedValues,
    this.labelText,
    this.hintText = 'Select option',
    this.required = false,
    this.multiOption = false,
    this.multiLineOption = false,
    this.searchable = false,
    this.enabled = true,
    this.onChanged,
    this.onMultiChanged,
    this.validator,
    this.displaySize,
  });

  final List<UOption<T>> options;
  final T? value;
  final List<T>? selectedValues;
  final String? labelText;
  final String hintText;
  final bool required;
  final bool multiOption;
  final bool multiLineOption;
  final bool searchable;
  final bool enabled;
  final ValueChanged<T?>? onChanged;
  final ValueChanged<List<T>>? onMultiChanged;
  final String? Function(dynamic)? validator;
  final UDisplaySize? displaySize;

  @override
  State<UOptionField<T>> createState() => _UOptionFieldState<T>();
}

class _UOptionFieldState<T> extends State<UOptionField<T>> {
  T? _singleValue;
  late List<T> _multiValues;

  @override
  void initState() {
    super.initState();
    _singleValue = widget.value;
    _multiValues = List<T>.from(widget.selectedValues ?? const []);
  }

  @override
  void didUpdateWidget(covariant UOptionField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) _singleValue = widget.value;
    if (widget.selectedValues != oldWidget.selectedValues) {
      _multiValues = List<T>.from(widget.selectedValues ?? const []);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.displaySize case final size?) return _build(context, size);
    return Obx(
      () => _build(
        context,
        UDisplaySizeController.instance.displaySize.value,
      ),
    );
  }

  Widget _build(BuildContext context, UDisplaySize size) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label = widget.labelText == null
        ? null
        : Text.rich(
            TextSpan(
              text: widget.labelText!,
              children: widget.required
                  ? [
                      TextSpan(
                        text: ' *',
                        style: TextStyle(
                          color: scheme.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ]
                  : const [],
            ),
            style: theme.textTheme.labelMedium,
          );

    if (!widget.multiOption && !widget.searchable) {
      return DropdownButtonFormField<T>(
        initialValue: _singleValue,
        isExpanded: true,
        hint: Text(widget.hintText, overflow: TextOverflow.ellipsis),
        decoration: _decoration(context, size, label),
        items: widget.options
            .map(
              (option) => DropdownMenuItem<T>(
                value: option.value,
                child: Text(
                  option.label,
                  maxLines: widget.multiLineOption ? null : 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
            .toList(),
        onChanged: widget.enabled
            ? (value) {
                setState(() => _singleValue = value);
                widget.onChanged?.call(value);
              }
            : null,
        validator: (value) => widget.validator?.call(value),
      );
    }

    final hasValue = widget.multiOption
        ? _multiValues.isNotEmpty
        : _singleValue != null;
    return FormField<dynamic>(
      initialValue: hasValue ? true : null,
      validator: (_) => widget.validator?.call(
        widget.multiOption ? _multiValues : _singleValue,
      ),
      builder: (fieldState) => InkWell(
        onTap: widget.enabled
            ? () async {
                await _openPicker(context, size);
                fieldState.didChange(
                  widget.multiOption
                      ? _multiValues.isNotEmpty
                      : _singleValue != null,
                );
              }
            : null,
        borderRadius: BorderRadius.circular(size.borderRadius + 6),
        child: InputDecorator(
          decoration: _decoration(
            context,
            size,
            label,
            errorText: fieldState.errorText,
          ).copyWith(
            suffixIcon: Icon(
              widget.multiOption
                  ? Icons.tune_rounded
                  : Icons.keyboard_arrow_down_rounded,
            ),
          ),
          child: Text(
            _displayText,
            maxLines: widget.multiLineOption ? 3 : 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: hasValue
                  ? scheme.onSurface
                  : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(
    BuildContext context,
    UDisplaySize size,
    Widget? label, {
    String? errorText,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(size.borderRadius + 6),
      borderSide: BorderSide(color: scheme.outlineVariant),
    );
    return InputDecoration(
      label: label,
      hintText: widget.hintText,
      errorText: errorText,
      isDense: true,
      filled: true,
      fillColor: scheme.surfaceContainerLowest.withValues(alpha: 0.82),
      contentPadding: size.fieldPadding,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: scheme.primary, width: 1.5),
      ),
    );
  }

  String get _displayText {
    if (widget.multiOption) {
      if (_multiValues.isEmpty) return widget.hintText;
      final labels = widget.options
          .where((option) => _multiValues.contains(option.value))
          .map((option) => option.label)
          .toList();
      return labels.isEmpty ? widget.hintText : labels.join(', ');
    }
    final match = widget.options.firstWhereOrNull(
      (option) => option.value == _singleValue,
    );
    return match?.label ?? widget.hintText;
  }

  Future<void> _openPicker(BuildContext context, UDisplaySize size) async {
    final isMulti = widget.multiOption;
    final selected = List<T>.from(_multiValues);
    var selectedSingle = _singleValue;
    var query = '';
    final searchController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final filtered = widget.options.where((option) {
            if (!widget.searchable || query.trim().isEmpty) return true;
            final term = query.trim().toLowerCase();
            return option.label.toLowerCase().contains(term) ||
                (option.subtitle?.toLowerCase().contains(term) ?? false);
          }).toList();

          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              4,
              20,
              20 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.68,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.labelText ?? (isMulti ? 'Select options' : 'Select option'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 14),
                  if (widget.searchable) ...[
                    TextField(
                      controller: searchController,
                      onChanged: (value) => setSheetState(() => query = value),
                      decoration: InputDecoration(
                        hintText: 'Search options',
                        prefixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Text(
                              'No options found',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          )
                        : ListView.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final option = filtered[index];
                              final isSelected = isMulti
                                  ? selected.contains(option.value)
                                  : selectedSingle == option.value;
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(option.label),
                                subtitle: option.subtitle == null
                                    ? null
                                    : Text(option.subtitle!),
                                trailing: isSelected
                                    ? Icon(
                                        Icons.check_circle_rounded,
                                        color: Theme.of(context).colorScheme.primary,
                                      )
                                    : isMulti
                                        ? const Icon(Icons.circle_outlined)
                                        : null,
                                onTap: () {
                                  if (isMulti) {
                                    setSheetState(() {
                                      if (isSelected) {
                                        selected.remove(option.value);
                                      } else {
                                        selected.add(option.value);
                                      }
                                    });
                                  } else {
                                    selectedSingle = option.value;
                                    setState(() => _singleValue = selectedSingle);
                                    widget.onChanged?.call(selectedSingle);
                                    Navigator.of(sheetContext).pop();
                                  }
                                },
                              );
                            },
                          ),
                  ),
                  if (isMulti) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              setState(() => _multiValues = selected);
                              widget.onMultiChanged?.call(
                                List<T>.unmodifiable(_multiValues),
                              );
                              Navigator.of(sheetContext).pop();
                            },
                            child: const Text('Apply'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
    searchController.dispose();
  }
}
