// lib/screens/editor/sections/experience_section.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/cv_model.dart';
import '../../../providers/cv_provider.dart';
import '../../../theme/app_theme.dart';

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CVProvider>(
      builder: (context, provider, _) {
        final experiences = provider.currentCV?.workExperiences ?? [];
        return Stack(
          children: [
            experiences.isEmpty
                ? _buildEmpty(context)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                    itemCount: experiences.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) => _ExperienceCard(
                      experience: experiences[i],
                      onEdit: () =>
                          _showForm(context, existing: experiences[i]),
                      onDelete: () =>
                          provider.removeWorkExperience(experiences[i].id),
                    ),
                  ),
            Positioned(
              bottom: 20,
              right: 20,
              child: FloatingActionButton.extended(
                heroTag: 'exp_fab',
                onPressed: () => _showForm(context),
                icon: const Icon(Icons.add),
                label: const Text('Add Experience'),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.work_outline,
              size: 56, color: AppTheme.textSecondary),
          const SizedBox(height: 16),
          Text('No work experience added',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          Text('Add your work history to strengthen your CV',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  void _showForm(BuildContext context, {WorkExperience? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ExperienceForm(existing: existing),
    );
  }
}

class _ExperienceCard extends StatelessWidget {
  final WorkExperience experience;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ExperienceCard(
      {required this.experience, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withAlpha((0.1 * 255).round()),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.business,
                    color: AppTheme.primaryBlue, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(experience.position,
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    Text(experience.company,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppTheme.primaryBlue)),
                  ],
                ),
              ),
              IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  onPressed: onEdit),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    size: 18, color: AppTheme.error),
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Remove Experience'),
                    content: const Text('Remove this work experience?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel')),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          onDelete();
                        },
                        style: TextButton.styleFrom(
                            foregroundColor: AppTheme.error),
                        child: const Text('Remove'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (experience.description.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Text(experience.description,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppTheme.textSecondary),
                maxLines: 3,
                overflow: TextOverflow.ellipsis),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined,
                  size: 12, color: AppTheme.textSecondary),
              const SizedBox(width: 4),
              Text(
                experience.isCurrent
                    ? '${experience.startDate} – Present'
                    : '${experience.startDate} – ${experience.endDate ?? ''}',
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: AppTheme.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExperienceForm extends StatefulWidget {
  final WorkExperience? existing;
  const _ExperienceForm({this.existing});

  @override
  State<_ExperienceForm> createState() => _ExperienceFormState();
}

class _ExperienceFormState extends State<_ExperienceForm> {
  late TextEditingController _company,
      _position,
      _startDate,
      _endDate,
      _description,
      _location;
  bool _isCurrent = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _company = TextEditingController(text: e?.company ?? '');
    _position = TextEditingController(text: e?.position ?? '');
    _startDate = TextEditingController(text: e?.startDate ?? '');
    _endDate = TextEditingController(text: e?.endDate ?? '');
    _description = TextEditingController(text: e?.description ?? '');
    _location = TextEditingController(text: e?.location ?? '');
    _isCurrent = e?.isCurrent ?? false;
  }

  @override
  void dispose() {
    for (final c in [
      _company,
      _position,
      _startDate,
      _endDate,
      _description,
      _location
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (_company.text.isEmpty || _position.text.isEmpty) return;
    final provider = context.read<CVProvider>();
    final exp = WorkExperience(
      id: widget.existing?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      company: _company.text,
      position: _position.text,
      startDate: _startDate.text,
      endDate: _isCurrent ? null : _endDate.text,
      isCurrent: _isCurrent,
      description: _description.text,
      location: _location.text.isEmpty ? null : _location.text,
    );
    if (widget.existing != null) {
      provider.updateWorkExperience(exp);
    } else {
      provider.addWorkExperience(exp);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
                child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                        color: AppTheme.border,
                        borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            Text(widget.existing != null ? 'Edit Experience' : 'Add Experience',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            TextField(
                controller: _company,
                decoration: const InputDecoration(labelText: 'Company *')),
            const SizedBox(height: 14),
            TextField(
                controller: _position,
                decoration:
                    const InputDecoration(labelText: 'Job Title / Position *')),
            const SizedBox(height: 14),
            TextField(
                controller: _location,
                decoration:
                    const InputDecoration(labelText: 'Location (optional)')),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                    child: TextField(
                        controller: _startDate,
                        decoration: const InputDecoration(
                            labelText: 'Start Date', hintText: 'Jan 2020'))),
                const SizedBox(width: 12),
                Expanded(
                  child: _isCurrent
                      ? Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                              border: Border.all(color: AppTheme.border),
                              borderRadius: BorderRadius.circular(12)),
                          child: const Text('Present',
                              style: TextStyle(color: AppTheme.textSecondary)),
                        )
                      : TextField(
                          controller: _endDate,
                          decoration: const InputDecoration(
                              labelText: 'End Date', hintText: 'Dec 2023')),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Checkbox(
                  value: _isCurrent,
                  onChanged: (v) => setState(() => _isCurrent = v ?? false),
                  activeColor: AppTheme.primaryBlue,
                ),
                const Text('Currently working here'),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _description,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText:
                    'Describe your responsibilities, achievements, and impact...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                child: Text(widget.existing != null
                    ? 'Update Experience'
                    : 'Add Experience'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
