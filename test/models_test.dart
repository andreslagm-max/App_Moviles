import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_tareas/models/task.dart';
import 'package:gestor_tareas/models/user.dart';

void main() {
  test('Task.fromJson y toJson conservan los datos', () {
    final json = {
      'id': 1,
      'userId': 2,
      'title': 'Estudiar Provider',
      'completed': true,
    };

    final task = Task.fromJson(json);

    expect(task.id, 1);
    expect(task.userId, 2);
    expect(task.title, 'Estudiar Provider');
    expect(task.completed, isTrue);
    expect(task.toJson(), json);
  });

  test('User.fromJson lee datos anidados de dirección y empresa', () {
    final user = User.fromJson({
      'id': 1,
      'name': 'Leanne Graham',
      'username': 'Bret',
      'email': 'Sincere@april.biz',
      'phone': '1-770-736-8031',
      'website': 'hildegard.org',
      'address': {'city': 'Gwenborough'},
      'company': {'name': 'Romaguera-Crona'},
    });

    expect(user.name, 'Leanne Graham');
    expect(user.city, 'Gwenborough');
    expect(user.companyName, 'Romaguera-Crona');
  });
}
