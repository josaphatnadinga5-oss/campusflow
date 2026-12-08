import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/auth_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/progress_ring.dart';
import '../widgets/stat_card.dart';
import '../widgets/task_tile.dart';
import 'detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback onSeeAll;

  const DashboardScreen({super.key, required this.onSeeAll});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Bonjour';
    if (h < 18) return 'Bon après-midi';
    return 'Bonsoir';
  }

  String _message(double p) {
    if (p >= 1) return 'Tout est terminé, bravo !';
    if (p >= 0.66) return 'Presque au bout, continue !';
    if (p >= 0.33) return 'Bon rythme, ne lâche rien.';
    return "C'est parti, une échéance à la fois.";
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
        final user = AuthService.instance.currentUser;
        final name = user?.name ?? 'toi';
        final top = MediaQuery.of(context).padding.top;
        final text = Theme.of(context).textTheme;
        final percent = (state.progress * 100).round();
        final upcoming = state.upcoming;

        return ListView(
          padding: const EdgeInsets.only(bottom: 110),
          children: [
            // ---------- En-tête ----------
            Container(
              padding: EdgeInsets.fromLTRB(20, top + 20, 20, 28),
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_greeting()}, ${firstName(name)}',
                              style: text.headlineSmall?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              capitalize(
                                DateFormat(
                                  'EEEE d MMMM',
                                  'fr_FR',
                                ).format(DateTime.now()),
                              ),
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      CircleAvatar(
                        backgroundColor: Colors.white24,
                        child: Text(
                          name.substring(0, 1).toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        ProgressRing(
                          value: state.progress,
                          size: 112,
                          strokeWidth: 12,
                          color: Colors.white,
                          trackColor: Colors.white24,
                          child: Text(
                            '$percent%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Ta progression',
                                style: TextStyle(color: Colors.white70),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${state.doneCount} sur ${state.total}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const Text(
                                'échéances terminées',
                                style: TextStyle(color: Colors.white70),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _message(state.progress),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ---------- Statistiques ----------
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: StatCard(
                      icon: Icons.pending_actions,
                      label: 'À faire',
                      value: '${state.pendingCount}',
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      icon: Icons.warning_amber_rounded,
                      label: 'En retard',
                      value: '${state.overdueCount}',
                      color: AppColors.danger,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      icon: Icons.check_circle_outline,
                      label: 'Terminées',
                      value: '${state.doneCount}',
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),

            // ---------- Graphique de la semaine ----------
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 24, 20, 10),
              child: _SectionTitle(
                title: 'Cette semaine',
                subtitle: 'Échéances restantes sur 7 jours',
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _WeekChart(counts: state.weekLoad),
            ),

            // ---------- Prochaines échéances ----------
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 12, 6),
              child: Row(
                children: [
                  const Expanded(
                    child: _SectionTitle(title: 'Prochaines échéances'),
                  ),
                  TextButton(
                    onPressed: onSeeAll,
                    child: const Text('Tout voir'),
                  ),
                ],
              ),
            ),
            if (upcoming.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text('Aucune échéance en attente. Profites-en !'),
                    ),
                  ),
                ),
              )
            else
              for (final t in upcoming)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: TaskTile(
                    task: t,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DetailScreen(taskId: t.id),
                      ),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;

  const _SectionTitle({required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        if (subtitle != null)
          Text(
            subtitle!,
            style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
          ),
      ],
    );
  }
}

class _WeekChart extends StatelessWidget {
  final List<int> counts;

  const _WeekChart({required this.counts});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final maxCount = counts.fold<int>(1, (m, c) => c > m ? c : m);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: SizedBox(
          height: 130,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < counts.length; i++)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        counts[i] == 0 ? '' : '${counts[i]}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          begin: 0,
                          end: counts[i] == 0
                              ? 6.0
                              : 14.0 + 56.0 * counts[i] / maxCount,
                        ),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutCubic,
                        builder: (context, h, _) => Container(
                          width: 22,
                          height: h,
                          decoration: BoxDecoration(
                            color: counts[i] == 0
                                ? colors.outlineVariant
                                : (i == 0
                                      ? AppColors.primary
                                      : AppColors.primary.withValues(
                                          alpha: 0.4,
                                        )),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        DateFormat('E', 'fr_FR')
                            .format(DateTime(now.year, now.month, now.day + i))
                            .substring(0, 1)
                            .toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: i == 0
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color: i == 0
                              ? AppColors.primary
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
