import 'package:flutter/material.dart';

/// Temporary placeholder body for screens not implemented yet.
/// Shows the title and the checklist of what must be built here.
/// Replace the screen's body with the real UI when you reach that step.
class TodoScaffold extends StatelessWidget {
  const TodoScaffold({super.key, required this.title, required this.todos, this.showAppBar = true});

  final String title;
  final List<String> todos;
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: showAppBar ? AppBar(title: Text(title)) : null,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('🚧 $title', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          for (final t in todos)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_box_outline_blank, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(t)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
