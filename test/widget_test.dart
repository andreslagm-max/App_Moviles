import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_tareas/models/task.dart';
import 'package:gestor_tareas/widgets/task_card.dart';

void main() {
  testWidgets('TaskCard muestra el título y avisa al tocar favorito',
      (tester) async {
    var toggled = false;
    const task = Task(
      id: 1,
      userId: 3,
      title: 'Tarea de prueba',
      completed: false,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskCard(
            task: task,
            isFavorite: false,
            onTap: () {},
            onFavoriteToggle: () => toggled = true,
          ),
        ),
      ),
    );

    expect(find.text('Tarea de prueba'), findsOneWidget);
    expect(find.text('Usuario #3 · Pendiente'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_border));
    expect(toggled, isTrue);
  });
}
