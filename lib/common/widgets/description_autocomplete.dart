import 'package:flutter/material.dart';

class DescriptionAutocomplete extends StatefulWidget {
  const DescriptionAutocomplete({
    super.key,
    required this.controller,
    required this.recentDescriptions,
    this.decoration,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final List<String> recentDescriptions;
  final InputDecoration? decoration;
  final int maxLines;

  @override
  State<DescriptionAutocomplete> createState() =>
      _DescriptionAutocompleteState();
}

class _DescriptionAutocompleteState extends State<DescriptionAutocomplete> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  List<String> _options(String query) {
    final term = query.trim().toLowerCase();
    final seen = <String>{};
    final startsWith = <String>[];
    final contains = <String>[];
    for (final raw in widget.recentDescriptions) {
      final value = raw.trim();
      if (value.isEmpty || !seen.add(value.toLowerCase())) continue;
      if (term.isEmpty || value.toLowerCase().startsWith(term)) {
        startsWith.add(value);
      } else if (value.toLowerCase().contains(term)) {
        contains.add(value);
      }
    }
    return [...startsWith, ...contains].take(12).toList();
  }

  void _select(String value) {
    widget.controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RawAutocomplete<String>(
      focusNode: _focusNode,
      textEditingController: widget.controller,
      optionsBuilder: (value) => _options(value.text),
      onSelected: _select,
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          maxLines: widget.maxLines,
          decoration: widget.decoration ??
              const InputDecoration(
                labelText: 'Description',
                hintText: 'Type or select a previous description',
              ),
          onFieldSubmitted: (_) => onSubmitted(),
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        final values = options.toList();
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            color: theme.colorScheme.surface,
            elevation: 8,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxHeight: 240,
                maxWidth: 420,
              ),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 6),
                shrinkWrap: true,
                itemCount: values.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) => ListTile(
                  dense: true,
                  title: Text(values[index]),
                  onTap: () => onSelected(values[index]),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
