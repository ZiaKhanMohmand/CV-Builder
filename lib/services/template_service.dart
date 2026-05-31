// lib/services/template_service.dart

class CVTemplate {
  final String id;
  final String name;
  final String description;
  final String previewAsset;
  final bool isPremium;
  final List<String> colors;
  final String category;

  const CVTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.previewAsset,
    required this.isPremium,
    required this.colors,
    required this.category,
  });
}

class TemplateService {
  static const List<CVTemplate> templates = [
    CVTemplate(
      id: 'modern',
      name: 'Modern',
      description: 'Clean, minimal design perfect for tech & business roles',
      previewAsset: 'assets/templates/modern.png',
      isPremium: false,
      colors: ['#2563EB', '#059669', '#7C3AED', '#DC2626', '#D97706'],
      category: 'Professional',
    ),
    CVTemplate(
      id: 'executive',
      name: 'Executive',
      description: 'Bold, authoritative layout for senior positions',
      previewAsset: 'assets/templates/executive.png',
      isPremium: true,
      colors: ['#1E293B', '#0F4C75', '#2D3748', '#1A1A2E'],
      category: 'Professional',
    ),
    CVTemplate(
      id: 'creative',
      name: 'Creative',
      description: 'Eye-catching design for designers & creatives',
      previewAsset: 'assets/templates/creative.png',
      isPremium: true,
      colors: ['#7C3AED', '#EC4899', '#F59E0B', '#10B981'],
      category: 'Creative',
    ),
    CVTemplate(
      id: 'minimal',
      name: 'Minimal',
      description: 'Ultra-clean, typography-focused minimalist layout',
      previewAsset: 'assets/templates/minimal.png',
      isPremium: true,
      colors: ['#374151', '#111827', '#4B5563'],
      category: 'Minimal',
    ),
    CVTemplate(
      id: 'two_column',
      name: 'Two Column',
      description: 'Space-efficient two-column layout, fits more content',
      previewAsset: 'assets/templates/two_column.png',
      isPremium: true,
      colors: ['#2563EB', '#0891B2', '#0D9488'],
      category: 'Professional',
    ),
    CVTemplate(
      id: 'infographic',
      name: 'Infographic',
      description: 'Visual skill bars and timeline layout',
      previewAsset: 'assets/templates/infographic.png',
      isPremium: true,
      colors: ['#7C3AED', '#2563EB', '#059669'],
      category: 'Creative',
    ),
    CVTemplate(
      id: 'academic',
      name: 'Academic',
      description: 'Traditional academic CV format for researchers',
      previewAsset: 'assets/templates/academic.png',
      isPremium: true,
      colors: ['#1E3A5F', '#2D4A7A', '#1A2F4D'],
      category: 'Academic',
    ),
    CVTemplate(
      id: 'ats_friendly',
      name: 'ATS-Friendly',
      description: 'Optimized to pass Applicant Tracking Systems',
      previewAsset: 'assets/templates/ats.png',
      isPremium: true,
      colors: ['#374151', '#1F2937', '#111827'],
      category: 'Professional',
    ),
  ];

  static CVTemplate? getById(String id) {
    try {
      return templates.firstWhere((t) => t.id == id);
    } catch (_) {
      return templates.first;
    }
  }
}

const List<String> skillCategories = [
  'Technical',
  'Soft Skills',
  'Tools',
  'Languages',
  'Design',
  'Management',
  'Marketing',
  'Other',
];

const List<String> languageProficiencies = [
  'Beginner',
  'Elementary',
  'Intermediate',
  'Upper-Intermediate',
  'Advanced',
  'Native',
];

const List<String> degreeTypes = [
  'High School Diploma',
  'Associate\'s Degree',
  'Bachelor\'s Degree',
  'Master\'s Degree',
  'Doctorate (PhD)',
  'Professional Degree',
  'Certificate',
  'Diploma',
  'Other',
];

const List<String> accentColors = [
  '#2563EB', // Blue
  '#059669', // Green
  '#7C3AED', // Purple
  '#DC2626', // Red
  '#D97706', // Amber
  '#0891B2', // Cyan
  '#EC4899', // Pink
  '#1E293B', // Dark slate
  '#374151', // Gray
];
