// lib/screens/editor/sections/summary_section.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/cv_provider.dart';
import '../../../theme/app_theme.dart';

class SummarySection extends StatefulWidget {
  const SummarySection({super.key});

  @override
  State<SummarySection> createState() => _SummarySectionState();
}

class _SummarySectionState extends State<SummarySection> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
        text: context.read<CVProvider>().currentCV?.summary ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.notes, color: AppTheme.primaryBlue),
              const SizedBox(width: 8),
              Text('Professional Summary',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'A compelling summary helps you stand out. Keep it 3-5 sentences.',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _controller,
            maxLines: 8,
            onChanged: (val) => context.read<CVProvider>().updateSummary(val),
            decoration: const InputDecoration(
              hintText:
                  'e.g. Passionate software engineer with 5+ years of experience building scalable web applications. Specialized in React and Node.js with a strong background in agile methodologies...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          ValueListenableBuilder(
            valueListenable: _controller,
            builder: (_, val, __) => Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '${_controller.text.length} characters',
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildTips(context),
        ],
      ),
    );
  }

  Widget _buildTips(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withAlpha((0.05 * 255).round()),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: AppTheme.primaryBlue.withAlpha((0.2 * 255).round())),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb_outline,
                  color: AppTheme.primaryBlue, size: 16),
              const SizedBox(width: 8),
              Text('Writing Tips',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppTheme.primaryBlue,
                        fontWeight: FontWeight.w600,
                      )),
            ],
          ),
          const SizedBox(height: 8),
          ...[
            'Start with your years of experience and specialty',
            'Mention 2-3 key skills or technologies',
            'Include a notable achievement or metric',
            'Tailor it to the specific job you\'re applying for',
          ].map((tip) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ',
                        style: TextStyle(color: AppTheme.primaryBlue)),
                    Expanded(
                        child: Text(tip,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppTheme.textSecondary))),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
