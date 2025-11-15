import 'package:flutter/material.dart';

class CustomDropdown<T> extends StatelessWidget {
  final String? labelText;
  final String? label;
  final String? hintText;
  final T? value;
  final List<T> items;
  final ValueChanged<T?>? onChanged;
  final String? Function(T?)? validator;
  final bool isRequired;
  final String Function(T?)? displayText;
  final Widget Function(T)? itemBuilder;

  const CustomDropdown({
    super.key,
    this.labelText,
    this.label,
    this.hintText,
    this.value,
    required this.items,
    this.onChanged,
    this.validator,
    this.isRequired = false,
    this.displayText,
    this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final finalLabel = label ?? labelText ?? '';
    final finalHint = hintText ?? '';

    return DropdownButtonFormField<T>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: isRequired ? '$finalLabel *' : finalLabel,
        hintText: finalHint,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      items: items.map((item) {
        if (itemBuilder != null) {
          return DropdownMenuItem<T>(value: item, child: itemBuilder!(item));
        }
        return DropdownMenuItem<T>(
          value: item,
          child: Text(displayText?.call(item) ?? item.toString()),
        );
      }).toList(),
      onChanged: onChanged,
      validator:
          validator ??
          (isRequired
              ? (value) {
                  if (value == null) {
                    return '$finalLabel مطلوب';
                  }
                  return null;
                }
              : null),
    );
  }
}
