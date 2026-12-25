import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'u_display_size.dart';

class UTextField extends StatefulWidget {
  const UTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.required = false,
    this.prefixIcon,
    this.suffixIcon,
    this.prefixText,
    this.suffixText,
    this.keyboardType,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.onTap,
    this.onClear,
    this.showClearButton = false,
    this.searchable = false,
    this.suggestions = const [],
    this.displaySize,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? labelText;
  final String? hintText;
  final bool required;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? prefixText;
  final String? suffixText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final VoidCallback? onTap;
  final VoidCallback? onClear;
  final bool showClearButton;
  final bool searchable;
  final List<String> suggestions;
  final UDisplaySize? displaySize;

  @override
  State<UTextField> createState() => _UTextFieldState();
}

class _UTextFieldState extends State<UTextField> {
  late TextEditingController _controller;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _focusNode = widget.focusNode ?? FocusNode();
  }

  @override
  void didUpdateWidget(covariant UTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (oldWidget.controller == null) _controller.dispose();
      _controller = widget.controller ?? TextEditingController();
    }
    if (oldWidget.focusNode != widget.focusNode) {
      if (oldWidget.focusNode == null) _focusNode.dispose();
      _focusNode = widget.focusNode ?? FocusNode();
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    if (widget.focusNode == null) _focusNode.dispose();
    super.dispose();
  }

  List<String> _filteredSuggestions(String query) {
    final normalizedQuery = query.trim().toLowerCase();
    final unique = <String>{};
    final startsWith = <String>[];
    final contains = <String>[];

    for (final raw in widget.suggestions) {
      final value = raw.trim();
      if (value.isEmpty || !unique.add(value.toLowerCase())) continue;
      final normalized = value.toLowerCase();
      if (normalizedQuery.isEmpty || normalized.startsWith(normalizedQuery)) {
        startsWith.add(value);
      } else if (normalized.contains(normalizedQuery)) {
        contains.add(value);
      }
    }
    return [...startsWith, ...contains].take(10).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.displaySize case final size?) {
      return _buildForSize(context, size);
    }
    return Obx(
      () => _buildForSize(
        context,
        UDisplaySizeController.instance.displaySize.value,
      ),
    );
  }

  Widget _buildForSize(BuildContext context, UDisplaySize size) {
    final field = widget.searchable
        ? RawAutocomplete<String>(
            focusNode: _focusNode,
            textEditingController: _controller,
            optionsBuilder: (value) => _filteredSuggestions(value.text),
            onSelected: (selection) {
              _controller.value = TextEditingValue(
                text: selection,
                selection: TextSelection.collapsed(offset: selection.length),
              );
              widget.onChanged?.call(selection);
            },
            fieldViewBuilder: (context, controller, focusNode, onSubmitted) =>
                _buildInput(context, size, controller, focusNode,
                    onSubmitted: (_) => onSubmitted()),
            optionsViewBuilder: (context, onSelected, options) => Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 8,
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxHeight: 240,
                    maxWidth: 420,
                  ),
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    shrinkWrap: true,
                    itemCount: options.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final option = options.elementAt(index);
                      return ListTile(
                        dense: true,
                        title: Text(option),
                        onTap: () => onSelected(option),
                      );
                    },
                  ),
                ),
              ),
            ),
          )
        : _buildInput(
            context,
            size,
            _controller,
            _focusNode,
            onSubmitted: widget.onFieldSubmitted,
          );

    if ((widget.maxLines ?? 1) > 1 || (widget.minLines ?? 1) > 1) {
      return field;
    }
    return SizedBox(height: size.fieldHeight, child: field);
  }

  Widget _buildInput(
    BuildContext context,
    UDisplaySize size,
    TextEditingController controller,
    FocusNode focusNode, {
    ValueChanged<String>? onSubmitted,
  }) {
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

    final suffix = widget.showClearButton &&
            controller.text.isNotEmpty &&
            !widget.readOnly &&
            widget.enabled
        ? IconButton(
            tooltip: 'Clear',
            visualDensity: VisualDensity.compact,
            onPressed: () {
              controller.clear();
              widget.onChanged?.call('');
              widget.onClear?.call();
              setState(() {});
            },
            icon: const Icon(Icons.close_rounded),
          )
        : widget.suffixIcon;

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(size.borderRadius + 6),
      borderSide: BorderSide(color: scheme.outlineVariant),
    );

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: widget.keyboardType,
      obscureText: widget.obscureText,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      inputFormatters: widget.inputFormatters,
      textCapitalization: widget.textCapitalization,
      style: theme.textTheme.bodyMedium,
      decoration: InputDecoration(
        label: label,
        hintText: widget.hintText,
        prefixIcon: widget.prefixIcon,
        suffixIcon: suffix,
        prefixText: widget.prefixText,
        suffixText: widget.suffixText,
        isDense: true,
        filled: true,
        fillColor: widget.enabled
            ? scheme.surfaceContainerLowest.withValues(alpha: 0.82)
            : scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        contentPadding: size.fieldPadding,
        border: border,
        enabledBorder: border,
        disabledBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),
      validator: widget.validator,
      onChanged: (value) {
        if (widget.showClearButton) setState(() {});
        widget.onChanged?.call(value);
      },
      onFieldSubmitted: onSubmitted,
      onTap: widget.onTap,
    );
  }
}
