import 'package:material_ui/material_ui.dart';

/// Selector desplegable para filtrar las tareas por usuario asignado.
class UserFilterDropdown extends StatelessWidget {
  const UserFilterDropdown({
    super.key,
    required this.users,
    required this.selectedUserId,
    required this.onChanged,
  });

  final Map<int, String> users;
  final int? selectedUserId;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final sortedEntries = users.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    final validSelection =
        selectedUserId != null && users.containsKey(selectedUserId)
        ? selectedUserId
        : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: DropdownButtonFormField<int?>(
        initialValue: validSelection,
        isExpanded: true,
        decoration: const InputDecoration(
          labelText: 'Filtrar por usuario',
          prefixIcon: Icon(Icons.person_outline),
          border: OutlineInputBorder(),
          isDense: true,
        ),
        items: [
          const DropdownMenuItem<int?>(
            value: null,
            child: Text('Todos los usuarios'),
          ),
          for (final entry in sortedEntries)
            DropdownMenuItem<int?>(
              value: entry.key,
              child: Text(entry.value, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: onChanged,
      ),
    );
  }
}
