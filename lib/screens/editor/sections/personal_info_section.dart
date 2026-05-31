// lib/screens/editor/sections/personal_info_section.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/cv_model.dart';
import '../../../providers/cv_provider.dart';
import '../../../theme/app_theme.dart';

class PersonalInfoSection extends StatefulWidget {
  const PersonalInfoSection({super.key});

  @override
  State<PersonalInfoSection> createState() => _PersonalInfoSectionState();
}

class _PersonalInfoSectionState extends State<PersonalInfoSection> {
  late Map<String, TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    final info = context.read<CVProvider>().currentCV?.personalInfo ??
        PersonalInfo.empty();
    _controllers = {
      'firstName': TextEditingController(text: info.firstName),
      'lastName': TextEditingController(text: info.lastName),
      'jobTitle': TextEditingController(text: info.jobTitle),
      'email': TextEditingController(text: info.email),
      'phone': TextEditingController(text: info.phone),
      'address': TextEditingController(text: info.address),
      'city': TextEditingController(text: info.city),
      'country': TextEditingController(text: info.country),
      'website': TextEditingController(text: info.website ?? ''),
      'linkedin': TextEditingController(text: info.linkedin ?? ''),
      'github': TextEditingController(text: info.github ?? ''),
    };
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final info = PersonalInfo(
      firstName: _controllers['firstName']!.text,
      lastName: _controllers['lastName']!.text,
      jobTitle: _controllers['jobTitle']!.text,
      email: _controllers['email']!.text,
      phone: _controllers['phone']!.text,
      address: _controllers['address']!.text,
      city: _controllers['city']!.text,
      country: _controllers['country']!.text,
      website: _controllers['website']!.text.isEmpty
          ? null
          : _controllers['website']!.text,
      linkedin: _controllers['linkedin']!.text.isEmpty
          ? null
          : _controllers['linkedin']!.text,
      github: _controllers['github']!.text.isEmpty
          ? null
          : _controllers['github']!.text,
    );
    context.read<CVProvider>().updatePersonalInfo(info);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(
              title: 'Personal Information', icon: Icons.person_outline),
          const SizedBox(height: 20),
          _buildPhotoRow(context),
          const SizedBox(height: 20),
          _buildRow([
            _Field('First Name', _controllers['firstName']!,
                onChanged: (_) => _save()),
            _Field('Last Name', _controllers['lastName']!,
                onChanged: (_) => _save()),
          ]),
          const SizedBox(height: 14),
          _buildField('Job Title / Headline', _controllers['jobTitle']!,
              onChanged: (_) => _save()),
          const SizedBox(height: 14),
          _buildRow([
            _Field('Email', _controllers['email']!,
                onChanged: (_) => _save(),
                keyboardType: TextInputType.emailAddress),
            _Field('Phone', _controllers['phone']!,
                onChanged: (_) => _save(), keyboardType: TextInputType.phone),
          ]),
          const SizedBox(height: 14),
          _buildField('Address', _controllers['address']!,
              onChanged: (_) => _save()),
          const SizedBox(height: 14),
          _buildRow([
            _Field('City', _controllers['city']!, onChanged: (_) => _save()),
            _Field('Country', _controllers['country']!,
                onChanged: (_) => _save()),
          ]),
          const SizedBox(height: 24),
          const _SectionTitle(
              title: 'Online Presence', icon: Icons.link, small: true),
          const SizedBox(height: 14),
          _buildField('Website / Portfolio', _controllers['website']!,
              onChanged: (_) => _save(), prefixText: 'https://'),
          const SizedBox(height: 14),
          _buildField('LinkedIn Profile', _controllers['linkedin']!,
              onChanged: (_) => _save(), prefixText: 'linkedin.com/in/'),
          const SizedBox(height: 14),
          _buildField('GitHub Profile', _controllers['github']!,
              onChanged: (_) => _save(), prefixText: 'github.com/'),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildPhotoRow(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 36,
          backgroundColor: AppTheme.primaryBlue.withAlpha((0.1 * 255).round()),
          child:
              const Icon(Icons.person, size: 36, color: AppTheme.primaryBlue),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.upload, size: 16),
              label: const Text('Upload Photo'),
              style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8)),
            ),
            const SizedBox(height: 4),
            Text('JPG or PNG, max 2MB',
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: AppTheme.textSecondary)),
          ],
        ),
      ],
    );
  }

  Widget _buildRow(List<_Field> fields) {
    return Row(
      children: fields
          .map((f) => Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: f == fields.last ? 0 : 10),
                  child: _buildField(f.label, f.controller,
                      onChanged: f.onChanged,
                      keyboardType: f.keyboardType,
                      prefixText: f.prefixText),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildField(String label, TextEditingController controller,
      {Function(String)? onChanged,
      TextInputType? keyboardType,
      String? prefixText}) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixText: prefixText,
      ),
    );
  }
}

class _Field {
  final String label;
  final TextEditingController controller;
  final Function(String)? onChanged;
  final TextInputType? keyboardType;
  final String? prefixText;
  const _Field(this.label, this.controller, {this.onChanged, this.keyboardType})
      : prefixText = null;
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool small;
  const _SectionTitle(
      {required this.title, required this.icon, this.small = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: small ? 16 : 20, color: AppTheme.primaryBlue),
        const SizedBox(width: 8),
        Text(
          title,
          style: small
              ? Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  )
              : Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
