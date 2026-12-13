import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('al abrir muestra la carga, no el mensaje de lista vacía', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(FakeApi()));

    expect(find.text('Cargando tareas...'), findsOneWidget);
    expect(find.textContaining('No hay tareas'), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('usa el modo oscuro del teléfono y textos en español', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(buildTestApp(FakeApi()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ver favoritos'));
    await tester.pumpAndSettle();

    final theme = Theme.of(tester.element(find.text('Favoritos')));
    expect(theme.brightness, Brightness.dark);
    expect(find.byTooltip('Atrás'), findsOneWidget);
  });
}
