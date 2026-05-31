// lib/screens/editor/sections/education_section.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/cv_model.dart';
import '../../../providers/cv_provider.dart';
import '../../../services/template_service.dart';
import '../../../theme/app_theme.dart';

class EducationSection extends StatelessWidget {
  const EducationSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CVProvider>(
      builder: (context, provider, _) {
        final edus = provider.currentCV?.educations ?? [];
        return Stack(
          children: [
            edus.isEmpty
                ? const Center(
                    child: Text('No education added yet',
                        style: TextStyle(color: AppTheme.textSecondary)))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                    itemCount: edus.length,
                    itemBuilder: (context, i) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: AppTheme.bgCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.border)),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                                color:
                                    Colors.green.withAlpha((0.1 * 255).round()),
                                borderRadius: BorderRadius.circular(8)),
                            child: const Icon(Icons.school_outlined,
                                color: Colors.green, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    '${edus[i].degree} in ${edus[i].fieldOfStudy}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13)),
                                Text(edus[i].institution,
                                    style: const TextStyle(
                                        color: Colors.green, fontSize: 12)),
                                Text(
                                    '${edus[i].startDate} – ${edus[i].isCurrent ? "Present" : (edus[i].endDate ?? "")}',
                                    style: const TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 11)),
                              ],
                            ),
                          ),
                          IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              onPressed: () =>
                                  _showForm(context, existing: edus[i])),
                          IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  size: 18, color: AppTheme.error),
                              onPressed: () =>
                                  provider.removeEducation(edus[i].id)),
                        ],
                      ),
                    ),
                  ),
            Positioned(
              bottom: 20,
              right: 20,
              child: FloatingActionButton.extended(
                heroTag: 'edu_fab',
                onPressed: () => _showForm(context),
                icon: const Icon(Icons.add),
                label: const Text('Add Education'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showForm(BuildContext context, {Education? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EducationForm(existing: existing),
    );
  }
}

class _EducationForm extends StatefulWidget {
  final Education? existing;
  const _EducationForm({this.existing});

  @override
  State<_EducationForm> createState() => _EducationFormState();
}

class _EducationFormState extends State<_EducationForm> {
  late TextEditingController _institution,
      _degree,
      _field,
      _startDate,
      _endDate,
      _gpa;
  bool _isCurrent = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _institution = TextEditingController(text: e?.institution ?? '');
    _degree = TextEditingController(text: e?.degree ?? '');
    _field = TextEditingController(text: e?.fieldOfStudy ?? '');
    _startDate = TextEditingController(text: e?.startDate ?? '');
    _endDate = TextEditingController(text: e?.endDate ?? '');
    _gpa = TextEditingController(text: e?.gpa ?? '');
    _isCurrent = e?.isCurrent ?? false;
  }

  void _submit() {
    if (_institution.text.isEmpty) return;
    final provider = context.read<CVProvider>();
    final edu = Education(
      id: widget.existing?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      institution: _institution.text,
      degree: _degree.text,
      fieldOfStudy: _field.text,
      startDate: _startDate.text,
      endDate: _isCurrent ? null : _endDate.text,
      isCurrent: _isCurrent,
      gpa: _gpa.text.isEmpty ? null : _gpa.text,
    );
    if (widget.existing != null) {
      provider.updateEducation(edu);
    } else {
      provider.addEducation(edu);
    }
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
            Text(widget.existing != null ? 'Edit Education' : 'Add Education',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            TextField(
                controller: _institution,
                decoration: const InputDecoration(
                    labelText: 'Institution / University *')),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue:
                  degreeTypes.contains(_degree.text) ? _degree.text : null,
              decoration: const InputDecoration(labelText: 'Degree Type'),
              items: degreeTypes
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) => _degree.text = v ?? '',
            ),
            const SizedBox(height: 14),
            TextField(
                controller: _field,
                decoration: const InputDecoration(labelText: 'Field of Study')),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                  child: TextField(
                      controller: _startDate,
                      decoration: const InputDecoration(
                          labelText: 'Start Year', hintText: '2018'))),
              const SizedBox(width: 12),
              Expanded(
                  child: _isCurrent
                      ? Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                              border: Border.all(color: AppTheme.border),
                              borderRadius: BorderRadius.circular(12)),
                          child: const Text('Present',
                              style: TextStyle(color: AppTheme.textSecondary)))
                      : TextField(
                          controller: _endDate,
                          decoration: const InputDecoration(
                              labelText: 'End Year', hintText: '2022'))),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Checkbox(
                  value: _isCurrent,
                  onChanged: (v) => setState(() => _isCurrent = v ?? false),
                  activeColor: AppTheme.primaryBlue),
              const Text('Currently studying here'),
            ]),
            const SizedBox(height: 14),
            TextField(
                controller: _gpa,
                decoration: const InputDecoration(
                    labelText: 'GPA (optional)', hintText: '3.8 / 4.0')),
            const SizedBox(height: 20),
            SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                    onPressed: _submit,
                    child: Text(
                        widget.existing != null ? 'Update' : 'Add Education'))),
          ],
        ),
      ),
    );
  }
}
