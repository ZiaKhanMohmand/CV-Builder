// lib/screens/editor/sections/skills_section.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/cv_model.dart';
import '../../../providers/cv_provider.dart';
import '../../../services/template_service.dart';
import '../../../theme/app_theme.dart';

class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CVProvider>(
      builder: (context, provider, _) {
        final skills = provider.currentCV?.skills ?? [];
        final grouped = <String, List<Skill>>{};
        for (final s in skills) {
          grouped.putIfAbsent(s.category, () => []).add(s);
        }

        return Stack(
          children: [
            skills.isEmpty
                ? const Center(
                    child: Text('No skills added yet',
                        style: TextStyle(color: AppTheme.textSecondary)))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                    children: grouped.entries
                        .map((entry) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Text(entry.key,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.textSecondary,
                                          fontSize: 12)),
                                ),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: entry.value
                                      .map((s) => _SkillChip(
                                          skill: s,
                                          onDelete: () =>
                                              provider.removeSkill(s.id)))
                                      .toList(),
                                ),
                                const SizedBox(height: 20),
                              ],
                            ))
                        .toList(),
                  ),
            Positioned(
              bottom: 20,
              right: 20,
              child: FloatingActionButton.extended(
                heroTag: 'skill_fab',
                onPressed: () => _showForm(context),
                icon: const Icon(Icons.add),
                label: const Text('Add Skill'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _SkillForm(),
    );
  }
}

class _SkillChip extends StatelessWidget {
  final Skill skill;
  final VoidCallback onDelete;
  const _SkillChip({required this.skill, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withAlpha((0.08 * 255).round()),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: AppTheme.primaryBlue.withAlpha((0.2 * 255).round())),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(skill.name,
              style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.primaryBlue,
                  fontWeight: FontWeight.w500)),
          const SizedBox(width: 6),
          Row(
              children: List.generate(
                  5,
                  (i) => Icon(
                        i < skill.level ? Icons.star : Icons.star_border,
                        size: 10,
                        color: AppTheme.primaryBlue.withAlpha(
                            ((i < skill.level ? 1 : 0.3) * 255).round()),
                      ))),
          const SizedBox(width: 4),
          GestureDetector(
              onTap: onDelete,
              child: const Icon(Icons.close,
                  size: 14, color: AppTheme.primaryBlue)),
        ],
      ),
    );
  }
}

class _SkillForm extends StatefulWidget {
  const _SkillForm();

  @override
  State<_SkillForm> createState() => _SkillFormState();
}

class _SkillFormState extends State<_SkillForm> {
  final _nameController = TextEditingController();
  String _category = 'Technical';
  int _level = 3;

  static const popularSkills = {
    'Technical': [
      'Flutter',
      'Dart',
      'React',
      'Node.js',
      'Python',
      'JavaScript',
      'TypeScript',
      'SQL',
      'Git',
      'Docker'
    ],
    'Design': ['Figma', 'Adobe XD', 'Photoshop', 'Illustrator', 'UI/UX Design'],
    'Soft Skills': [
      'Leadership',
      'Communication',
      'Problem Solving',
      'Teamwork',
      'Time Management'
    ],
    'Tools': ['Jira', 'Notion', 'Slack', 'VS Code', 'Postman'],
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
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
            Text('Add Skill',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                    labelText: 'Skill Name *',
                    hintText: 'e.g. Flutter, Python, Leadership')),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: skillCategories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v ?? 'Technical'),
            ),
            const SizedBox(height: 14),
            Text('Proficiency Level',
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: AppTheme.textSecondary)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: _level.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    activeColor: AppTheme.primaryBlue,
                    onChanged: (v) => setState(() => _level = v.round()),
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: Text(
                    [
                      '',
                      'Beginner',
                      'Basic',
                      'Intermediate',
                      'Advanced',
                      'Expert'
                    ][_level],
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.primaryBlue,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text('Quick Add:',
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: AppTheme.textSecondary)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: (popularSkills[_category] ?? [])
                  .map((s) => GestureDetector(
                        onTap: () => _nameController.text = s,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                              color: AppTheme.bgLight,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppTheme.border)),
                          child: Text(s, style: const TextStyle(fontSize: 12)),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_nameController.text.isEmpty) return;
                  context.read<CVProvider>().addSkill(Skill(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        name: _nameController.text,
                        level: _level,
                        category: _category,
                      ));
                  Navigator.pop(context);
                },
                child: const Text('Add Skill'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
