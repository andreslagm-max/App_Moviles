import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app.dart';

void main() {
  /// Abre la app con una tarea creada en el teléfono y entra al detalle.
  Future<void> openDetail(WidgetTester tester, String title) async {
    SharedPreferences.setMockInitialValues({
      'local_tasks': savedTask(id: 500),
      'favorite_ids': ['500'],
    });
    await tester.pumpWidget(buildTestApp(FakeApi()));
    await tester.pumpAndSettle();
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  Future<String?> saved(String key) async =>
      (await SharedPreferences.getInstance()).get(key)?.toString();

  testWidgets('una tarea creada se puede completar y volver a pendiente', (
    tester,
  ) async {
    await openDetail(tester, 'Tarea del teléfono');
    expect(find.text('Mi tarea'), findsOneWidget);

    await tester.tap(find.text('Marcar como completada'));
    await tester.pumpAndSettle();
    expect(find.text('Completada'), findsOneWidget);
    expect(await saved('local_tasks'), contains('"completed":true'));

    await tester.tap(find.text('Marcar como pendiente'));
    await tester.pumpAndSettle();
    expect(find.text('Pendiente'), findsOneWidget);
  });

  testWidgets('al editar cambian el título y el usuario del detalle', (
    tester,
  ) async {
    await openDetail(tester, 'Tarea del teléfono');

    await tester.tap(find.byTooltip('Editar tarea'));
    await tester.pumpAndSettle();
    expect(find.text('Tarea del teléfono'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Título nuevo');
    await tester.tap(find.text('Ana Torres'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Luis Vera').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();

    expect(find.text('Título nuevo'), findsOneWidget);
    expect(find.text('Luis Vera'), findsOneWidget);
    expect(await saved('local_tasks'), contains('Título nuevo'));
  });

  testWidgets('borrar pide confirmación y quita la tarea y el favorito', (
    tester,
  ) async {
    await openDetail(tester, 'Tarea del teléfono');

    await tester.tap(find.byTooltip('Borrar tarea'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(await saved('local_tasks'), contains('Tarea del teléfono'));

    await tester.tap(find.byTooltip('Borrar tarea'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Borrar'));
    await tester.pumpAndSettle();

    expect(find.text('Mis tareas'), findsOneWidget);
    expect(find.text('Tarea del teléfono'), findsNothing);
    expect(await saved('local_tasks'), '[]');
    expect(await saved('favorite_ids'), '[]');
  });

  testWidgets('las tareas de la API son de solo lectura', (tester) async {
    await openDetail(tester, 'Pagar proveedores');

    expect(find.text('Tarea #2'), findsOneWidget);
    expect(find.byTooltip('Editar tarea'), findsNothing);
    expect(find.byTooltip('Borrar tarea'), findsNothing);
    expect(find.textContaining('Marcar como'), findsNothing);
  });
}
