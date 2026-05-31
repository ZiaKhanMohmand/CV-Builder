// lib/models/cv_model.dart

class CVModel {
  final String id;
  final String title;
  final String templateId;
  final PersonalInfo personalInfo;
  final List<WorkExperience> workExperiences;
  final List<Education> educations;
  final List<Skill> skills;
  final List<Project> projects;
  final List<Certification> certifications;
  final List<Language> languages;
  final String? summary;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String accentColor;

  CVModel({
    required this.id,
    required this.title,
    required this.templateId,
    required this.personalInfo,
    required this.workExperiences,
    required this.educations,
    required this.skills,
    required this.projects,
    required this.certifications,
    required this.languages,
    this.summary,
    required this.createdAt,
    required this.updatedAt,
    this.accentColor = '#2563EB',
  });

  factory CVModel.empty() {
    final now = DateTime.now();
    return CVModel(
      id: now.millisecondsSinceEpoch.toString(),
      title: 'My Resume',
      templateId: 'modern',
      personalInfo: PersonalInfo.empty(),
      workExperiences: [],
      educations: [],
      skills: [],
      projects: [],
      certifications: [],
      languages: [],
      createdAt: now,
      updatedAt: now,
    );
  }

  CVModel copyWith({
    String? id,
    String? title,
    String? templateId,
    PersonalInfo? personalInfo,
    List<WorkExperience>? workExperiences,
    List<Education>? educations,
    List<Skill>? skills,
    List<Project>? projects,
    List<Certification>? certifications,
    List<Language>? languages,
    String? summary,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? accentColor,
  }) =>
      CVModel(
        id: id ?? this.id,
        title: title ?? this.title,
        templateId: templateId ?? this.templateId,
        personalInfo: personalInfo ?? this.personalInfo,
        workExperiences: workExperiences ?? this.workExperiences,
        educations: educations ?? this.educations,
        skills: skills ?? this.skills,
        projects: projects ?? this.projects,
        certifications: certifications ?? this.certifications,
        languages: languages ?? this.languages,
        summary: summary ?? this.summary,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? DateTime.now(),
        accentColor: accentColor ?? this.accentColor,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'templateId': templateId,
        'personalInfo': personalInfo.toJson(),
        'workExperiences': workExperiences.map((e) => e.toJson()).toList(),
        'educations': educations.map((e) => e.toJson()).toList(),
        'skills': skills.map((e) => e.toJson()).toList(),
        'projects': projects.map((e) => e.toJson()).toList(),
        'certifications': certifications.map((e) => e.toJson()).toList(),
        'languages': languages.map((e) => e.toJson()).toList(),
        'summary': summary,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'accentColor': accentColor,
      };

  factory CVModel.fromJson(Map<String, dynamic> j) => CVModel(
        id: j['id'],
        title: j['title'],
        templateId: j['templateId'],
        personalInfo: PersonalInfo.fromJson(j['personalInfo']),
        workExperiences: (j['workExperiences'] as List)
            .map((e) => WorkExperience.fromJson(e))
            .toList(),
        educations: (j['educations'] as List)
            .map((e) => Education.fromJson(e))
            .toList(),
        skills: (j['skills'] as List).map((e) => Skill.fromJson(e)).toList(),
        projects:
            (j['projects'] as List).map((e) => Project.fromJson(e)).toList(),
        certifications: (j['certifications'] as List)
            .map((e) => Certification.fromJson(e))
            .toList(),
        languages:
            (j['languages'] as List).map((e) => Language.fromJson(e)).toList(),
        summary: j['summary'],
        createdAt: DateTime.parse(j['createdAt']),
        updatedAt: DateTime.parse(j['updatedAt']),
        accentColor: j['accentColor'] ?? '#2563EB',
      );
}

class PersonalInfo {
  final String firstName,
      lastName,
      jobTitle,
      email,
      phone,
      address,
      city,
      country;
  final String? website, linkedin, github, photoPath;

  PersonalInfo({
    required this.firstName,
    required this.lastName,
    required this.jobTitle,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    required this.country,
    this.website,
    this.linkedin,
    this.github,
    this.photoPath,
  });

  factory PersonalInfo.empty() => PersonalInfo(
        firstName: '',
        lastName: '',
        jobTitle: '',
        email: '',
        phone: '',
        address: '',
        city: '',
        country: '',
      );

  String get fullName => '$firstName $lastName'.trim();

  Map<String, dynamic> toJson() => {
        'firstName': firstName,
        'lastName': lastName,
        'jobTitle': jobTitle,
        'email': email,
        'phone': phone,
        'address': address,
        'city': city,
        'country': country,
        'website': website,
        'linkedin': linkedin,
        'github': github,
        'photoPath': photoPath,
      };

  factory PersonalInfo.fromJson(Map<String, dynamic> j) => PersonalInfo(
        firstName: j['firstName'] ?? '',
        lastName: j['lastName'] ?? '',
        jobTitle: j['jobTitle'] ?? '',
        email: j['email'] ?? '',
        phone: j['phone'] ?? '',
        address: j['address'] ?? '',
        city: j['city'] ?? '',
        country: j['country'] ?? '',
        website: j['website'],
        linkedin: j['linkedin'],
        github: j['github'],
        photoPath: j['photoPath'],
      );
}

class WorkExperience {
  final String id, company, position, startDate, description;
  final String? endDate, location;
  final bool isCurrent;

  WorkExperience({
    required this.id,
    required this.company,
    required this.position,
    required this.startDate,
    required this.description,
    this.endDate,
    this.location,
    this.isCurrent = false,
  });

  factory WorkExperience.empty() => WorkExperience(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        company: '',
        position: '',
        startDate: '',
        description: '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'company': company,
        'position': position,
        'startDate': startDate,
        'endDate': endDate,
        'isCurrent': isCurrent,
        'description': description,
        'location': location,
      };

  factory WorkExperience.fromJson(Map<String, dynamic> j) => WorkExperience(
        id: j['id'],
        company: j['company'],
        position: j['position'],
        startDate: j['startDate'],
        endDate: j['endDate'],
        isCurrent: j['isCurrent'] ?? false,
        description: j['description'],
        location: j['location'],
      );
}

class Education {
  final String id, institution, degree, fieldOfStudy, startDate;
  final String? endDate, gpa, description;
  final bool isCurrent;

  Education({
    required this.id,
    required this.institution,
    required this.degree,
    required this.fieldOfStudy,
    required this.startDate,
    this.endDate,
    this.gpa,
    this.description,
    this.isCurrent = false,
  });

  factory Education.empty() => Education(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        institution: '',
        degree: '',
        fieldOfStudy: '',
        startDate: '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'institution': institution,
        'degree': degree,
        'fieldOfStudy': fieldOfStudy,
        'startDate': startDate,
        'endDate': endDate,
        'isCurrent': isCurrent,
        'gpa': gpa,
        'description': description,
      };

  factory Education.fromJson(Map<String, dynamic> j) => Education(
        id: j['id'],
        institution: j['institution'],
        degree: j['degree'],
        fieldOfStudy: j['fieldOfStudy'],
        startDate: j['startDate'],
        endDate: j['endDate'],
        isCurrent: j['isCurrent'] ?? false,
        gpa: j['gpa'],
        description: j['description'],
      );
}

class Skill {
  final String id, name, category;
  final int level;

  Skill(
      {required this.id,
      required this.name,
      required this.level,
      required this.category});

  factory Skill.empty() => Skill(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: '',
        level: 3,
        category: 'Technical',
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'level': level, 'category': category};

  factory Skill.fromJson(Map<String, dynamic> j) => Skill(
      id: j['id'], name: j['name'], level: j['level'], category: j['category']);
}

class Project {
  final String id, name, description;
  final String? url, startDate, endDate;
  final List<String> technologies;

  Project({
    required this.id,
    required this.name,
    required this.description,
    required this.technologies,
    this.url,
    this.startDate,
    this.endDate,
  });

  factory Project.empty() => Project(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: '',
        description: '',
        technologies: [],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'url': url,
        'technologies': technologies,
        'startDate': startDate,
        'endDate': endDate,
      };

  factory Project.fromJson(Map<String, dynamic> j) => Project(
        id: j['id'],
        name: j['name'],
        description: j['description'],
        url: j['url'],
        technologies: List<String>.from(j['technologies']),
        startDate: j['startDate'],
        endDate: j['endDate'],
      );
}

class Certification {
  final String id, name, issuer;
  final String? date, credentialId, url;

  Certification({
    required this.id,
    required this.name,
    required this.issuer,
    this.date,
    this.credentialId,
    this.url,
  });

  factory Certification.empty() => Certification(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: '',
        issuer: '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'issuer': issuer,
        'date': date,
        'credentialId': credentialId,
        'url': url,
      };

  factory Certification.fromJson(Map<String, dynamic> j) => Certification(
        id: j['id'],
        name: j['name'],
        issuer: j['issuer'],
        date: j['date'],
        credentialId: j['credentialId'],
        url: j['url'],
      );
}

class Language {
  final String id, name, proficiency;

  Language({required this.id, required this.name, required this.proficiency});

  factory Language.empty() => Language(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: '',
        proficiency: 'Intermediate',
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'proficiency': proficiency};

  factory Language.fromJson(Map<String, dynamic> j) =>
      Language(id: j['id'], name: j['name'], proficiency: j['proficiency']);
}
