import 'package:material_ui/material_ui.dart';

import '../models/task_filter.dart';

/// Fila de chips para elegir el filtro de tareas.
class FilterBar extends StatelessWidget {
  const FilterBar({super.key, required this.selected, required this.onChanged});

  final TaskFilter selected;
  final ValueChanged<TaskFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        for (final filter in TaskFilter.values)
          ChoiceChip(
            label: Text(filter.label),
            selected: filter == selected,
            onSelected: (_) => onChanged(filter),
          ),
      ],
    );
  }
}
