import 'package:material_ui/material_ui.dart';

import '../models/user.dart';

/// Muestra los datos del usuario asignado a una tarea.
class UserInfoCard extends StatelessWidget {
  const UserInfoCard({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(child: Text(user.name.isEmpty ? '?' : user.name[0])),
            title: Text(user.name),
            subtitle: Text('@${user.username}'),
          ),
          _InfoRow(icon: Icons.email, text: user.email),
          _InfoRow(icon: Icons.phone, text: user.phone),
          _InfoRow(icon: Icons.language, text: user.website),
          _InfoRow(icon: Icons.location_city, text: user.city),
          _InfoRow(icon: Icons.business, text: user.companyName),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ListTile(dense: true, leading: Icon(icon), title: Text(text));
  }
}
