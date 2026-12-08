import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  String? _courseId;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _date = DateTime(now.year, now.month, now.day + 1);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  DateTime _inDays(int days) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + days);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: _inDays(0),
      lastDate: _inDays(365 * 3),
    );
    if (picked != null) {
      setState(() => _date = DateTime(picked.year, picked.month, picked.day));
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    AppState.instance.add(
      Task(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleCtrl.text.trim(),
        dueDate: _date,
        courseId: _courseId!,
      ),
    );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(const SnackBar(content: Text('Échéance ajoutée')));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final colors = Theme.of(context).colorScheme;
    const quick = [
      (0, "Aujourd'hui"),
      (1, 'Demain'),
      (3, 'Dans 3 jours'),
      (7, 'Dans 1 semaine'),
    ];
    final isQuick = quick.any((q) => _inDays(q.$1) == _date);

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 22),
      child: Text(
        text,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle échéance')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              label('Titre'),
              TextFormField(
                controller: _titleCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Ex. : Rapport de TP Réseaux',
                  prefixIcon: Icon(Icons.edit_outlined),
                ),
                validator: (v) {
                  final value = v?.trim() ?? '';
                  if (value.isEmpty) return 'Le titre est obligatoire';
                  if (value.length < 3) return 'Au moins 3 caractères';
                  return null;
                },
              ),
              label('Cours'),
              FormField<String>(
                validator: (_) => _courseId == null ? 'Choisis un cours' : null,
                builder: (field) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in state.courses)
                          ChoiceChip(
                            label: Text(c.name),
                            selected: _courseId == c.id,
                            showCheckmark: false,
                            selectedColor: courseColor(c.id)
                                .withValues(alpha: 0.2),
                            avatar: CircleAvatar(
                              radius: 6,
                              backgroundColor: courseColor(c.id),
                            ),
                            onSelected: (_) {
                              setState(() => _courseId = c.id);
                              field.didChange(c.id);
                            },
                          ),
                      ],
                    ),
                    if (field.hasError)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          field.errorText!,
                          style: const TextStyle(
                            color: AppColors.danger,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              label('Date limite'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final q in quick)
                    ChoiceChip(
                      label: Text(q.$2),
                      selected: _inDays(q.$1) == _date,
                      showCheckmark: false,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _inDays(q.$1) == _date ? Colors.white : null,
                      ),
                      onSelected: (_) => setState(() => _date = _inDays(q.$1)),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.calendar_month, size: 18),
                    label: const Text('Autre date'),
                    onPressed: _pickDate,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        capitalize(
                          DateFormat('EEEE d MMMM y', 'fr_FR').format(_date),
                        ),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isQuick ? colors.onSurface : AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.check),
                label: const Text('Enregistrer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
