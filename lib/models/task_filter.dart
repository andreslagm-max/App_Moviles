/// Filtros disponibles en la lista de tareas.
enum TaskFilter {
  all('Todas'),
  pending('Pendientes'),
  completed('Completadas');

  const TaskFilter(this.label);

  final String label;
}
