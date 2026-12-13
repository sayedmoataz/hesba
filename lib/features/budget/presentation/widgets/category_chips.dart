import 'package:material_ui/material_ui.dart';

/// A category that can be picked for an expense.
typedef CategoryChoice = ({int id, String name, int? usualAmount});

/// One-tap category chips. Picking one stays optional: tapping the picked
/// chip again clears it.
class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.categories,
    required this.selected,
    required this.onChanged,
  });

  final List<CategoryChoice> categories;
  final int? selected;
  final ValueChanged<CategoryChoice?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final c in categories)
          ChoiceChip(
            key: Key('category-${c.id}'),
            label: Text(c.name),
            selected: selected == c.id,
            onSelected: (on) => onChanged(on ? c : null),
          ),
      ],
    );
  }
}
