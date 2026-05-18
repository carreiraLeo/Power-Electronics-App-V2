import 'package:flutter/material.dart';

class MultiSelectFormField extends FormField<Set<String>> {
  MultiSelectFormField({
    super.key,
    required String title,
    required List<String> items,
    required Function(Set<String> selectedItems) onSelectionChanged,
    super.onSaved,
    super.validator,
    Set<String> initialValue = const {},
  }) : super(
          initialValue: initialValue,
          builder: (FormFieldState<Set<String>> state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () async {
                    final selectedValues = await showDialog<Set<String>>(
                      context: state.context,
                      builder: (BuildContext context) {
                        return MultiSelectDialog(
                          items: items,
                          initialSelectedValues: state.value ?? {},
                        );
                      },
                    );

                    if (selectedValues != null) {
                      state.didChange(selectedValues);
                      onSelectionChanged(selectedValues);
                    }
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: title,
                      border: const OutlineInputBorder(),
                      errorText: state.errorText,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            state.value == null || state.value!.isEmpty
                                ? 'Selecione'
                                : state.value!.join(', '),
                             overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
}

class MultiSelectDialog extends StatefulWidget {
  final List<String> items;
  final Set<String> initialSelectedValues;

  const MultiSelectDialog({
    super.key,
    required this.items,
    required this.initialSelectedValues,
  });

  @override
  State<MultiSelectDialog> createState() => _MultiSelectDialogState();
}

class _MultiSelectDialogState extends State<MultiSelectDialog> {
  late Set<String> _selectedValues;

  @override
  void initState() {
    super.initState();
    _selectedValues = Set.from(widget.initialSelectedValues);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Selecione os Dados'),
      content: SingleChildScrollView(
        child: ListBody(
          children: widget.items.map((item) {
            return CheckboxListTile(
              value: _selectedValues.contains(item),
              title: Text(item),
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (isChecked) {
                setState(() {
                  if (isChecked ?? false) {
                    _selectedValues.add(item);
                  } else {
                    _selectedValues.remove(item);
                  }
                });
              },
            );
          }).toList(),
        ),
      ),
      actions: [
        TextButton(
          child: const Text('Cancelar'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        ElevatedButton(
          child: const Text('OK'),
          onPressed: () => Navigator.of(context).pop(_selectedValues),
        ),
      ],
    );
  }
}