// lib/screens/editor/sections/projects_section.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/cv_model.dart';
import '../../../providers/cv_provider.dart';
import '../../../theme/app_theme.dart';

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CVProvider>(
      builder: (context, provider, _) {
        final projects = provider.currentCV?.projects ?? [];
        return Stack(
          children: [
            projects.isEmpty
                ? const Center(
                    child: Text('No projects added yet',
                        style: TextStyle(color: AppTheme.textSecondary)))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                    itemCount: projects.length,
                    itemBuilder: (context, i) {
                      final p = projects[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                            color: AppTheme.bgCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.border)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                    child: Text(p.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14))),
                                IconButton(
                                    icon: const Icon(Icons.edit_outlined,
                                        size: 18),
                                    onPressed: () =>
                                        _showForm(context, existing: p)),
                                IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        size: 18, color: AppTheme.error),
                                    onPressed: () =>
                                        provider.removeProject(p.id)),
                              ],
                            ),
                            Text(p.description,
                                style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                            if (p.technologies.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                children: p.technologies
                                    .map((t) => Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                              color: Colors.purple.withAlpha(
                                                  (0.1 * 255).round()),
                                              borderRadius:
                                                  BorderRadius.circular(8)),
                                          child: Text(t,
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.purple)),
                                        ))
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
            Positioned(
              bottom: 20,
              right: 20,
              child: FloatingActionButton.extended(
                heroTag: 'proj_fab',
                onPressed: () => _showForm(context),
                icon: const Icon(Icons.add),
                label: const Text('Add Project'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showForm(BuildContext context, {Project? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ProjectForm(existing: existing),
    );
  }
}

class _ProjectForm extends StatefulWidget {
  final Project? existing;
  const _ProjectForm({this.existing});

  @override
  State<_ProjectForm> createState() => _ProjectFormState();
}

class _ProjectFormState extends State<_ProjectForm> {
  late TextEditingController _name, _description, _url, _techInput;
  List<String> _technologies = [];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _description = TextEditingController(text: e?.description ?? '');
    _url = TextEditingController(text: e?.url ?? '');
    _techInput = TextEditingController();
    _technologies = List.from(e?.technologies ?? []);
  }

  void _submit() {
    if (_name.text.isEmpty) return;
    final proj = Project(
      id: widget.existing?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      name: _name.text,
      description: _description.text,
      url: _url.text.isEmpty ? null : _url.text,
      technologies: _technologies,
    );
    final provider = context.read<CVProvider>();
    if (widget.existing != null) provider.removeProject(widget.existing!.id);
    provider.addProject(proj);
    Navigator.pop(context);
  }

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
            Text(widget.existing != null ? 'Edit Project' : 'Add Project',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Project Name *')),
            const SizedBox(height: 14),
            TextField(
                controller: _description,
                maxLines: 3,
                decoration: const InputDecoration(
                    labelText: 'Description', alignLabelWithHint: true)),
            const SizedBox(height: 14),
            TextField(
                controller: _url,
                decoration: const InputDecoration(
                    labelText: 'Project URL (optional)',
                    prefixText: 'https://')),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                    child: TextField(
                        controller: _techInput,
                        decoration: const InputDecoration(
                            labelText: 'Technologies',
                            hintText: 'Flutter, Dart...'))),
                const SizedBox(width: 8),
                IconButton(
                  icon:
                      const Icon(Icons.add_circle, color: AppTheme.primaryBlue),
                  onPressed: () {
                    if (_techInput.text.isNotEmpty) {
                      setState(() {
                        _technologies.add(_techInput.text);
                        _techInput.clear();
                      });
                    }
                  },
                ),
              ],
            ),
            if (_technologies.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _technologies
                    .map((t) => Chip(
                          label: Text(t, style: const TextStyle(fontSize: 12)),
                          deleteIcon: const Icon(Icons.close, size: 14),
                          onDeleted: () =>
                              setState(() => _technologies.remove(t)),
                        ))
                    .toList(),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                    onPressed: _submit,
                    child: Text(
                        widget.existing != null ? 'Update' : 'Add Project'))),
          ],
        ),
      ),
    );
  }
}
