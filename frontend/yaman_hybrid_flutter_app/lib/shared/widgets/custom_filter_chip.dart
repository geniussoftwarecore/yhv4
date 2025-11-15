import 'package:flutter/material.dart';

class CustomFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final ValueChanged<bool>? onSelected;
  final Color? selectedColor;
  final Color? unselectedColor;
  final EdgeInsets? padding;

  const CustomFilterChip({
    // ignore: use_super_parameters
    super.key,
    required this.label,
    this.isSelected = false,
    this.onSelected,
    this.selectedColor,
    this.unselectedColor,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final selectedBgColor = selectedColor ?? Theme.of(context).primaryColor;
    final unselectedBgColor = unselectedColor ?? Colors.grey.shade200;

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: onSelected,
      backgroundColor: unselectedBgColor,
      selectedColor: selectedBgColor,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
      ),
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? selectedBgColor : Colors.grey.shade300,
          width: 1,
        ),
      ),
    );
  }
}
