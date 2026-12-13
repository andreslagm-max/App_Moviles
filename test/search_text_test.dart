import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_tareas/providers/task_provider.dart';
import 'package:gestor_tareas/services/storage_service.dart';
import 'package:gestor_tareas/utils/search_text.dart';

import 'helpers/test_app.dart';

void main() {
  test('normaliza tildes, mayúsculas y espacios, pero conserva la ñ', () {
    expect(
      normalizeForSearch('  REVISIÓN del Pingüino '),
      'revision del pinguino',
    );
    expect(normalizeForSearch('Año'), 'año');
  });

  test('la búsqueda no depende de tildes ni de espacios al final', () async {
    final provider = TaskProvider(FakeApi().service, StorageService());
    await provider.loadTasks();

    for (final query in ['revision', 'REVISIÓN', 'inventario ']) {
      provider.setQuery(query);
      expect(
        provider.visibleTasks.single.title,
        'Revisión del inventario',
        reason: 'búsqueda: "$query"',
      );
    }
  });
}
