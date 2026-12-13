import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app.dart';

void main() {
  late FakeApi api;

  setUp(() {
    api = FakeApi();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('sin internet se ven las tareas guardadas en el teléfono', (
    tester,
  ) async {
    api.online = false;
    SharedPreferences.setMockInitialValues({'local_tasks': savedTask()});

    await tester.pumpWidget(buildTestApp(api));
    await tester.pumpAndSettle();

    expect(find.text('Tarea del teléfono'), findsOneWidget);
    expect(find.textContaining('No se pudo actualizar'), findsOneWidget);
  });

  testWidgets('sin internet y sin tareas guardadas se muestra el error', (
    tester,
  ) async {
    api.online = false;

    await tester.pumpWidget(buildTestApp(api));
    await tester.pumpAndSettle();
    expect(find.textContaining('No se pudieron cargar'), findsOneWidget);

    api.online = true;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Pagar proveedores'), findsOneWidget);
  });

  testWidgets('si falla una recarga se conserva la lista', (tester) async {
    await tester.pumpWidget(buildTestApp(api));
    await tester.pumpAndSettle();

    api.online = false;
    await tester.tap(find.byTooltip('Actualizar tareas'));
    await tester.pumpAndSettle();

    expect(find.text('Pagar proveedores'), findsOneWidget);
    expect(find.textContaining('No se pudo actualizar'), findsOneWidget);
  });

  testWidgets('avisa si hay favoritos que no se pueden mostrar', (
    tester,
  ) async {
    api.online = false;
    SharedPreferences.setMockInitialValues({
      'favorite_ids': ['1'],
    });

    await tester.pumpWidget(buildTestApp(api));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ver favoritos'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Aún no tienes'), findsNothing);
    expect(find.textContaining('Hay 1 favorito'), findsOneWidget);

    api.online = true;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Revisión del inventario'), findsOneWidget);
  });
}
