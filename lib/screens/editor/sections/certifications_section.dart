// lib/screens/editor/sections/certifications_section.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/cv_model.dart';
import '../../../providers/cv_provider.dart';
import '../../../theme/app_theme.dart';

class CertificationsSection extends StatelessWidget {
  const CertificationsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CVProvider>(
      builder: (context, provider, _) {
        final certs = provider.currentCV?.certifications ?? [];
        return Stack(
          children: [
            certs.isEmpty
                ? const Center(
                    child: Text('No certifications added',
                        style: TextStyle(color: AppTheme.textSecondary)))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                    itemCount: certs.length,
                    itemBuilder: (context, i) {
                      final c = certs[i];
                      return Container(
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
                                  color: Colors.amber
                                      .withAlpha((0.15 * 255).round()),
                                  borderRadius: BorderRadius.circular(8)),
                              child: const Icon(Icons.verified_outlined,
                                  color: Colors.amber, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13)),
                                  Text(c.issuer,
                                      style: const TextStyle(
                                          color: Colors.amber, fontSize: 12)),
                                  if (c.date != null)
                                    Text(c.date!,
                                        style: const TextStyle(
                                            color: AppTheme.textSecondary,
                                            fontSize: 11)),
                                ],
                              ),
                            ),
                            IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    size: 18, color: AppTheme.error),
                                onPressed: () =>
                                    provider.removeCertification(c.id)),
                          ],
                        ),
                      );
                    },
                  ),
            Positioned(
              bottom: 20,
              right: 20,
              child: FloatingActionButton.extended(
                heroTag: 'cert_fab',
                onPressed: () => _showForm(context),
                icon: const Icon(Icons.add),
                label: const Text('Add Certification'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showForm(BuildContext context) {
    final nameCtrl = TextEditingController();
    final issuerCtrl = TextEditingController();
    final dateCtrl = TextEditingController();
    final credCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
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
              Text('Add Certification',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 20),
              TextField(
                  controller: nameCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Certification Name *')),
              const SizedBox(height: 14),
              TextField(
                  controller: issuerCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Issuing Organization *')),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                    child: TextField(
                        controller: dateCtrl,
                        decoration: const InputDecoration(
                            labelText: 'Issue Date', hintText: 'Jan 2023'))),
                const SizedBox(width: 12),
                Expanded(
                    child: TextField(
                        controller: credCtrl,
                        decoration: const InputDecoration(
                            labelText: 'Credential ID (opt)'))),
              ]),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (nameCtrl.text.isEmpty || issuerCtrl.text.isEmpty) {
                      return;
                    }
                    context.read<CVProvider>().addCertification(Certification(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          name: nameCtrl.text,
                          issuer: issuerCtrl.text,
                          date: dateCtrl.text.isEmpty ? null : dateCtrl.text,
                          credentialId:
                              credCtrl.text.isEmpty ? null : credCtrl.text,
                        ));
                    Navigator.pop(context);
                  },
                  child: const Text('Add Certification'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
