import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_tareas/providers/task_provider.dart';
import 'package:gestor_tareas/screens/create_task_screen.dart';
import 'package:gestor_tareas/services/api_service.dart';
import 'package:gestor_tareas/services/storage_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late TaskProvider provider;

  Future<void> openForm(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final api = ApiService(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode([
            {'id': 1, 'name': 'Leanne Graham'},
            {'id': 2, 'name': 'Ervin Howell'},
          ]),
          200,
        ),
      ),
    );
    provider = TaskProvider(api, StorageService());

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ApiService>.value(value: api),
          ChangeNotifierProvider<TaskProvider>.value(value: provider),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CreateTaskScreen()),
                ),
                child: const Text('Abrir formulario'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir formulario'));
    await tester.pumpAndSettle();
  }

  testWidgets('pide elegir el usuario asignado antes de guardar', (
    tester,
  ) async {
    await openForm(tester);

    await tester.enterText(find.byType(TextFormField), 'Revisar el informe');
    await tester.tap(find.text('Guardar tarea'));
    await tester.pump();

    expect(find.text('Selecciona el usuario asignado'), findsOneWidget);
    expect(provider.allTasks, isEmpty);
  });

  testWidgets('guarda la tarea con el ID del usuario elegido por nombre', (
    tester,
  ) async {
    await openForm(tester);

    await tester.enterText(find.byType(TextFormField), 'Revisar el informe');
    await tester.tap(find.text('Usuario asignado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ervin Howell').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar tarea'));
    await tester.pumpAndSettle();

    expect(provider.allTasks, hasLength(1));
    expect(provider.allTasks.first.title, 'Revisar el informe');
    expect(provider.allTasks.first.userId, 2);
    expect(find.text('Tarea creada correctamente'), findsOneWidget);
  });

  testWidgets('el error del título desaparece al corregirlo', (tester) async {
    await openForm(tester);

    await tester.enterText(find.byType(TextFormField).first, 'abc');
    await tester.tap(find.text('Guardar tarea'));
    await tester.pumpAndSettle();
    expect(find.textContaining('al menos 5 caracteres'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'abcdef');
    await tester.pumpAndSettle();
    expect(find.textContaining('al menos 5 caracteres'), findsNothing);
  });
}
