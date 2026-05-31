// lib/screens/editor/sections/languages_section.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/cv_model.dart';
import '../../../providers/cv_provider.dart';
import '../../../services/template_service.dart';
import '../../../theme/app_theme.dart';

class LanguagesSection extends StatelessWidget {
  const LanguagesSection({super.key});

  static const Map<String, double> _proficiencyMap = {
    'Beginner': 0.2,
    'Elementary': 0.35,
    'Intermediate': 0.55,
    'Upper-Intermediate': 0.7,
    'Advanced': 0.85,
    'Native': 1.0,
  };

  @override
  Widget build(BuildContext context) {
    return Consumer<CVProvider>(
      builder: (context, provider, _) {
        final langs = provider.currentCV?.languages ?? [];
        return Stack(
          children: [
            langs.isEmpty
                ? const Center(
                    child: Text('No languages added',
                        style: TextStyle(color: AppTheme.textSecondary)))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                    itemCount: langs.length,
                    itemBuilder: (context, i) {
                      final l = langs[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                            color: AppTheme.bgCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.border)),
                        child: Row(
                          children: [
                            const Icon(Icons.language_outlined,
                                color: AppTheme.primaryBlue, size: 24),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(l.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14)),
                                      Text(l.proficiency,
                                          style: const TextStyle(
                                              color: AppTheme.primaryBlue,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500)),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value:
                                          _proficiencyMap[l.proficiency] ?? 0.5,
                                      backgroundColor: AppTheme.border,
                                      color: AppTheme.primaryBlue,
                                      minHeight: 6,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    size: 18, color: AppTheme.error),
                                onPressed: () => provider.removeLanguage(l.id)),
                          ],
                        ),
                      );
                    },
                  ),
            Positioned(
              bottom: 20,
              right: 20,
              child: FloatingActionButton.extended(
                heroTag: 'lang_fab',
                onPressed: () => _showForm(context),
                icon: const Icon(Icons.add),
                label: const Text('Add Language'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showForm(BuildContext context) {
    final nameCtrl = TextEditingController();
    String proficiency = 'Intermediate';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => Container(
          decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
              Text('Add Language',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 20),
              TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Language *',
                      hintText: 'e.g. English, French, Urdu')),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: proficiency,
                decoration:
                    const InputDecoration(labelText: 'Proficiency Level'),
                items: languageProficiencies
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (v) =>
                    setState(() => proficiency = v ?? 'Intermediate'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (nameCtrl.text.isEmpty) return;
                    context.read<CVProvider>().addLanguage(Language(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          name: nameCtrl.text,
                          proficiency: proficiency,
                        ));
                    Navigator.pop(context);
                  },
                  child: const Text('Add Language'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
