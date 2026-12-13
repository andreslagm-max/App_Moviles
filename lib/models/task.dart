/// Representa una tarea (todo) de JSONPlaceholder o creada localmente.
class Task {
  final int id;
  final int userId;
  final String title;
  final bool completed;

  const Task({
    required this.id,
    required this.userId,
    required this.title,
    required this.completed,
  });

  /// Copia de la tarea con los datos que cambiaron.
  Task copyWith({int? userId, String? title, bool? completed}) {
    return Task(
      id: id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      completed: completed ?? this.completed,
    );
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as int,
      userId: json['userId'] as int,
      title: json['title'] as String? ?? '',
      completed: json['completed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'completed': completed,
    };
  }
}
