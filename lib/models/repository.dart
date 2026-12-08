import 'course.dart';
import 'task.dart';
import 'user.dart';

/// Date ISO située [days] jours à partir d'aujourd'hui (négatif = passé).
String _inDays(int days) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + days).toIso8601String();
}

class CampusRepository {
  Future<List<Task>> loadTasks() async {
    await Future.delayed(const Duration(milliseconds: 600));
    final data = <Map<String, dynamic>>[
      {
        'id': 't1',
        'title': 'Rapport de TP Réseaux',
        'dueDate': _inDays(-2),
        'courseId': 'c1',
      },
      {
        'id': 't2',
        'title': 'Projet Flutter - atelier 3',
        'dueDate': _inDays(-1),
        'courseId': 'c2',
        'done': true,
      },
      {
        'id': 't3',
        'title': 'Exposé Télécommunications',
        'dueDate': _inDays(0),
        'courseId': 'c5',
      },
      {
        'id': 't4',
        'title': "Compte rendu d'électronique",
        'dueDate': _inDays(1),
        'courseId': 'c4',
      },
      {
        'id': 't5',
        'title': "Devoir d'automatique",
        'dueDate': _inDays(3),
        'courseId': 'c3',
      },
      {
        'id': 't6',
        'title': 'Quiz Réseaux',
        'dueDate': _inDays(5),
        'courseId': 'c1',
      },
      {
        'id': 't7',
        'title': "Maquette de l'application",
        'dueDate': _inDays(6),
        'courseId': 'c2',
      },
      {
        'id': 't8',
        'title': 'Rapport de TP Électronique',
        'dueDate': _inDays(-4),
        'courseId': 'c4',
        'done': true,
      },
      {
        'id': 't9',
        'title': 'Étude de cas Automatique',
        'dueDate': _inDays(9),
        'courseId': 'c3',
      },
      {
        'id': 't10',
        'title': 'Examen Télécommunications',
        'dueDate': _inDays(12),
        'courseId': 'c5',
      },
      {
        'id': 't11',
        'title': 'Lecture du chapitre 4 Réseaux',
        'dueDate': _inDays(-6),
        'courseId': 'c1',
        'done': true,
      },
      {
        'id': 't12',
        'title': "Fiche de révision d'automatique",
        'dueDate': _inDays(-3),
        'courseId': 'c3',
        'done': true,
      },
    ];
    return data.map(Task.fromJson).toList();
  }

  Future<List<Course>> loadCourses() async {
    await Future.delayed(const Duration(milliseconds: 600));
    final data = <Map<String, dynamic>>[
      {'id': 'c1', 'name': 'Réseaux informatiques', 'teacher': 'M. Traoré'},
      {'id': 'c2', 'name': 'Développement mobile', 'teacher': 'Mme Ouédraogo'},
      {'id': 'c3', 'name': 'Automatique', 'teacher': 'Dr Sawadogo'},
      {'id': 'c4', 'name': 'Électronique', 'teacher': 'M. Kaboré'},
      {'id': 'c5', 'name': 'Télécommunications', 'teacher': 'Mme Zongo'},
    ];
    return data.map(Course.fromJson).toList();
  }

  Future<User> loadUser() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return User.fromJson({
      'id': 'u1',
      'name': 'Josaphat',
      'email': 'josaphat@exemple.com',
    });
  }
}
