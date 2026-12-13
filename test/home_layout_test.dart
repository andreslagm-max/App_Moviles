import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app.dart';

void main() {
  /// Abre la app con el tamaño, el teclado y la letra indicados.
  Future<void> openApp(
    WidgetTester tester, {
    required Size size,
    double keyboard = 0,
    double textScale = 1,
  }) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(buildTestApp(FakeApi()));
    await tester.pumpAndSettle();
  }

  testWidgets('en horizontal se puede llegar a las tareas', (tester) async {
    await openApp(tester, size: const Size(915, 412));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -250));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Pagar proveedores').hitTestable(), findsOneWidget);
  });

  testWidgets('en horizontal con el teclado abierto no se desborda', (
    tester,
  ) async {
    await openApp(tester, size: const Size(915, 412), keyboard: 260);

    expect(tester.takeException(), isNull);
  });

  testWidgets('con letra al 200 % el resumen no se desborda', (tester) async {
    await openApp(tester, size: const Size(412, 915), textScale: 2);

    expect(tester.takeException(), isNull);
  });

  testWidgets('con el teclado abierto se oculta el botón Nueva tarea', (
    tester,
  ) async {
    await openApp(tester, size: const Size(412, 915), keyboard: 300);

    expect(find.text('Nueva tarea'), findsNothing);
  });

  testWidgets('al recargar, la lista sigue visible', (tester) async {
    await openApp(tester, size: const Size(412, 915));

    await tester.tap(find.byTooltip('Actualizar tareas'));
    // Primero termina la animación de entrada del indicador.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();

    expect(find.byType(RefreshProgressIndicator), findsOneWidget);
    expect(find.text('Cargando tareas...'), findsNothing);
    expect(find.text('Pagar proveedores'), findsOneWidget);
    await tester.pumpAndSettle();
  });
}
