
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/course.dart';
import '../models/repository.dart';
import '../models/task.dart';

import 'detail_screen.dart';
import 'form_screen.dart';

class EcheancesScreen extends StatefulWidget {
  const EcheancesScreen({super.key});

  @override
  State<EcheancesScreen> createState() => _EcheancesScreenState();
}

class _EcheancesScreenState extends State<EcheancesScreen> {
  List<Task> _tasks = [];
  Map<String, String> _courseNames = {};
  bool _loading = true;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // Charger les échéances et les cours
  Future<void> _load() async {
    final repo = CampusRepository();

    final results = await Future.wait([
      repo.loadTasks(),
      repo.loadCourses(),
    ]);

    final tasks = results[0] as List<Task>;
    final courses = results[1] as List<Course>;

    if (!mounted) return;

    setState(() {
      _tasks = tasks;
      _courseNames = {
        for (final c in courses) c.id: c.name,
      };
      _loading = false;
    });
  }

  // Ouvrir les détails d'une échéance
  Future<void> _openDetail(int i) async {
    final task = _tasks[i];

    final updated = await Navigator.of(context).push<Task>(
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          task: task,
          courseName:
          _courseNames[task.courseId] ?? 'Cours inconnu',
        ),
      ),
    );

    if (updated != null && mounted) {
      setState(() {
        _tasks[i] = updated;
      });
    }
  }

  // Ajouter une nouvelle échéance
  Future<void> _addTask() async {
    final task = await Navigator.of(context).push<Task>(
      MaterialPageRoute(
        builder: (_) => FormScreen(
          courseNames: _courseNames,
        ),
      ),
    );

    if (task != null && mounted) {
      setState(() {
        _tasks.add(task);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Échéance ajoutée'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Échéances'),
      ),

      body: _loading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : _tasks.isEmpty
          ? const Center(
        child: Text('Aucune échéance pour le moment'),
      )
          : ListView.builder(
        itemCount: _tasks.length,
        itemBuilder: (context, i) {
          final task = _tasks[i];

          return ListTile(
            leading: Icon(
              task.done
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
            ),
            title: Text(task.title),
            subtitle: Text(
              DateFormat('dd/MM/yyyy')
                  .format(task.dueDate),
            ),
            onTap: () => _openDetail(i),
          );
        },
      ),

      // Bouton pour ajouter une échéance
      floatingActionButton: FloatingActionButton(
        onPressed: _addTask,
        child: const Icon(Icons.add),
      ),

      // Barre de navigation inférieure
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          setState(() {
            _index = i;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.event),
            label: 'Échéances',
          ),
          NavigationDestination(
            icon: Icon(Icons.school),
            label: 'Cours',
          ),
        ],
      ),
    );
  }
}
