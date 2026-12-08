import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../models/course.dart';
import '../models/repository.dart';
import '../models/task.dart';

/// État partagé par tous les écrans : échéances, cours et indicateurs.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  List<Task> _tasks = [];
  List<Course> _courses = [];
  bool loading = true;
  bool _started = false;

  List<Task> get tasks => List.unmodifiable(_tasks);
  List<Course> get courses => List.unmodifiable(_courses);

  Future<void> load() async {
    if (_started) return;
    _started = true;
    final repo = CampusRepository();
    final results = await Future.wait([repo.loadTasks(), repo.loadCourses()]);
    _tasks = results[0] as List<Task>;
    _courses = results[1] as List<Course>;
    loading = false;
    notifyListeners();
  }

  // ---------- Recherche ----------

  Course? courseById(String id) {
    for (final c in _courses) {
      if (c.id == id) return c;
    }
    return null;
  }

  Task? taskById(String id) {
    for (final t in _tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  // ---------- Dates ----------

  static DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Nombre de jours entre aujourd'hui et l'échéance (négatif = en retard).
  int daysUntil(Task t) {
    final now = DateTime.now();
    final a = DateTime.utc(t.dueDate.year, t.dueDate.month, t.dueDate.day);
    final b = DateTime.utc(now.year, now.month, now.day);
    return a.difference(b).inDays;
  }

  bool isOverdue(Task t) => !t.done && daysUntil(t) < 0;

  String dueLabel(Task t) {
    if (t.done) return 'Terminée';
    final d = daysUntil(t);
    if (d < -1) return 'En retard de ${-d} jours';
    if (d == -1) return "En retard d'1 jour";
    if (d == 0) return "Aujourd'hui";
    if (d == 1) return 'Demain';
    if (d < 7) return 'Dans $d jours';
    return DateFormat('d MMM', 'fr_FR').format(t.dueDate);
  }

  // ---------- Indicateurs ----------

  int get total => _tasks.length;
  int get doneCount => _tasks.where((t) => t.done).length;
  int get overdueCount => _tasks.where(isOverdue).length;
  int get pendingCount => _tasks.where((t) => !t.done && !isOverdue(t)).length;
  double get progress => _tasks.isEmpty ? 0 : doneCount / _tasks.length;

  List<Task> get sorted {
    final list = [..._tasks];
    list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list;
  }

  /// Les trois prochaines échéances non terminées (retards en premier).
  List<Task> get upcoming => sorted.where((t) => !t.done).take(3).toList();

  /// Échéances restantes pour chacun des 7 prochains jours.
  List<int> get weekLoad {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = DateTime(now.year, now.month, now.day + i);
      return _tasks.where((t) => !t.done && dayOf(t.dueDate) == day).length;
    });
  }

  List<Task> tasksForCourse(String id) =>
      _tasks.where((t) => t.courseId == id).toList();

  double courseProgress(String id) {
    final list = tasksForCourse(id);
    if (list.isEmpty) return 0;
    return list.where((t) => t.done).length / list.length;
  }

  // ---------- Actions ----------

  void toggle(String id) {
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i < 0) return;
    _tasks[i] = _tasks[i].copyWith(done: !_tasks[i].done);
    notifyListeners();
  }

  void add(Task task) {
    _tasks.add(task);
    notifyListeners();
  }

  void remove(String id) {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}
