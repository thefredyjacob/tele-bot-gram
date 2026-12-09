import 'package:material_ui/material_ui.dart';
import 'nav_shell.dart';

class FeatureScreen extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const FeatureScreen({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return NavShell(
      currentIndex: 3,
      title: title,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 52, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 20),
              Text(title, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
              const SizedBox(height: 10),
              Text(description, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              const Chip(avatar: Icon(Icons.construction, size: 16), label: Text('Planned module')),
            ],
          ),
        ),
      ),
    );
  }
}
