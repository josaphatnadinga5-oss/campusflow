import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';

class DetailScreen extends StatelessWidget {
  final Task task;
  final String courseName;

  const DetailScreen({super.key, required this.task, required this.courseName});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Détail')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(task.title, style: text.headlineSmall),
                    const SizedBox(height: 12),
                    Text('Cours : $courseName', style: text.bodyLarge),
                    const SizedBox(height: 4),
                    Text(
                      'Échéance : ${DateFormat('dd/MM/yyyy').format(task.dueDate)}',
                      style: text.bodyLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.done ? 'Statut : fait' : 'Statut : à faire',
                      style: text.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: task.done
                  ? null
                  : () => Navigator.of(context).pop(task.copyWith(done: true)),
              child: const Text('Marquer comme fait'),
            ),
          ],
        ),
      ),
    );
  }
}