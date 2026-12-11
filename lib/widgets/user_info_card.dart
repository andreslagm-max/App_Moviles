import 'package:material_ui/material_ui.dart';

import '../models/user.dart';

/// Muestra los datos del usuario asignado a una tarea.
class UserInfoCard extends StatelessWidget {
  const UserInfoCard({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Información del usuario ${user.name}',
      child: Card(
        child: Column(
          children: [
            ListTile(
              leading: CircleAvatar(
                child: Text(user.name.isEmpty ? '?' : user.name[0]),
              ),
              title: Text(user.name),
              subtitle: Text('@${user.username}'),
            ),
            _InfoRow(
              icon: Icons.email,
              semanticLabel: 'Correo electrónico',
              text: user.email,
            ),
            _InfoRow(
              icon: Icons.phone,
              semanticLabel: 'Teléfono',
              text: user.phone,
            ),
            _InfoRow(
              icon: Icons.language,
              semanticLabel: 'Sitio web',
              text: user.website,
            ),
            _InfoRow(
              icon: Icons.location_city,
              semanticLabel: 'Ciudad',
              text: user.city,
            ),
            _InfoRow(
              icon: Icons.business,
              semanticLabel: 'Empresa',
              text: user.companyName,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.semanticLabel,
    required this.text,
  });

  final IconData icon;
  final String semanticLabel;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$semanticLabel: $text',
      child: ListTile(
        dense: true,
        leading: Icon(icon, semanticLabel: semanticLabel),
        title: Text(text),
      ),
    );
  }
}
