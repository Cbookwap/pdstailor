import 'package:flutter/material.dart';
import 'package:tailor_assistant/core/theme/app_colors.dart';

class RelationshipPicker extends StatelessWidget {
  final String? selectedType;
  final Function(String?) onChanged;

  const RelationshipPicker({
    super.key,
    this.selectedType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Relationship (Optional)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            _RelationshipChip(
              label: 'Spouse',
              icon: Icons.favorite,
              isSelected: selectedType == 'spouse',
              onTap: () => onChanged(selectedType == 'spouse' ? null : 'spouse'),
            ),
            _RelationshipChip(
              label: 'Child',
              icon: Icons.child_care,
              isSelected: selectedType == 'child',
              onTap: () => onChanged(selectedType == 'child' ? null : 'child'),
            ),
            _RelationshipChip(
              label: 'Parent',
              icon: Icons.elderly,
              isSelected: selectedType == 'parent',
              onTap: () => onChanged(selectedType == 'parent' ? null : 'parent'),
            ),
            _RelationshipChip(
              label: 'Sibling',
              icon: Icons.people_outline,
              isSelected: selectedType == 'sibling',
              onTap: () => onChanged(selectedType == 'sibling' ? null : 'sibling'),
            ),
          ],
        ),
      ],
    );
  }
}

class _RelationshipChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RelationshipChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: isSelected ? Colors.white : AppColors.primary),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (_) => onTap(),
      backgroundColor: AppColors.surfaceVariant,
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }
}
