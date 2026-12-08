import 'package:flutter/material.dart';

import '../models/task.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/task_tile.dart';
import 'detail_screen.dart';

enum _Filter { toutes, aFaire, enRetard, terminees }

class EcheancesScreen extends StatefulWidget {
  const EcheancesScreen({super.key});

  @override
  State<EcheancesScreen> createState() => _EcheancesScreenState();
}

class _EcheancesScreenState extends State<EcheancesScreen> {
  _Filter _filter = _Filter.toutes;

  String _label(_Filter f) => switch (f) {
    _Filter.toutes => 'Toutes',
    _Filter.aFaire => 'À faire',
    _Filter.enRetard => 'En retard',
    _Filter.terminees => 'Terminées',
  };

  bool _test(AppState s, _Filter f, Task t) => switch (f) {
    _Filter.toutes => true,
    _Filter.aFaire => !t.done,
    _Filter.enRetard => s.isOverdue(t),
    _Filter.terminees => t.done,
  };

  Widget _swipeBackground(
    IconData icon,
    Color color,
    Alignment alignment,
    String label,
  ) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        if (state.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        final colors = Theme.of(context).colorScheme;
        final all = state.sorted;
        final items = all.where((t) => _test(state, _filter, t)).toList();

        final sections = <String, List<Task>>{
          'En retard': [],
          "Aujourd'hui": [],
          'Cette semaine': [],
          'Plus tard': [],
          'Terminées': [],
        };
        for (final t in items) {
          if (t.done) {
            sections['Terminées']!.add(t);
          } else if (state.isOverdue(t)) {
            sections['En retard']!.add(t);
          } else {
            final d = state.daysUntil(t);
            if (d == 0) {
              sections["Aujourd'hui"]!.add(t);
            } else if (d <= 7) {
              sections['Cette semaine']!.add(t);
            } else {
              sections['Plus tard']!.add(t);
            }
          }
        }

        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 110),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Text(
                  'Échéances',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: Text(
                  '${state.pendingCount + state.overdueCount} à faire · '
                  '${state.overdueCount} en retard',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (final f in _Filter.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            '${_label(f)} '
                            '(${all.where((t) => _test(state, f, t)).length})',
                          ),
                          selected: _filter == f,
                          showCheckmark: false,
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _filter == f ? Colors.white : null,
                          ),
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 80),
                  child: Column(
                    children: [
                      Icon(Icons.task_alt, size: 64, color: colors.outline),
                      const SizedBox(height: 12),
                      const Text(
                        'Rien à afficher ici',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Change de filtre ou ajoute une échéance.',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              for (final entry in sections.entries)
                if (entry.value.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                    child: Row(
                      children: [
                        Text(
                          entry.key,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: entry.key == 'En retard'
                                ? AppColors.danger
                                : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${entry.value.length}',
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  for (final t in entry.value)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: Dismissible(
                        key: ValueKey(t.id),
                        background: _swipeBackground(
                          Icons.check_circle,
                          AppColors.success,
                          Alignment.centerLeft,
                          t.done ? 'Remettre à faire' : 'Terminer',
                        ),
                        secondaryBackground: _swipeBackground(
                          Icons.delete_outline,
                          AppColors.danger,
                          Alignment.centerRight,
                          'Supprimer',
                        ),
                        confirmDismiss: (direction) async {
                          if (direction == DismissDirection.startToEnd) {
                            state.toggle(t.id);
                            return false;
                          }
                          return true;
                        },
                        onDismissed: (_) {
                          state.remove(t.id);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: const Text('Échéance supprimée'),
                                action: SnackBarAction(
                                  label: 'Annuler',
                                  onPressed: () => state.add(t),
                                ),
                              ),
                            );
                        },
                        child: TaskTile(
                          task: t,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => DetailScreen(taskId: t.id),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
            ],
          ),
        );
      },
    );
  }
}
