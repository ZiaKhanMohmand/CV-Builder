// lib/providers/cv_provider.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cv_model.dart';

class CVProvider extends ChangeNotifier {
  static const String _key = 'cv_list';
  List<CVModel> _cvList = [];
  CVModel? _currentCV;

  List<CVModel> get cvList => _cvList;
  CVModel? get currentCV => _currentCV;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      final list = jsonDecode(raw) as List;
      _cvList = list.map((e) => CVModel.fromJson(e)).toList().reversed.toList();
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(_cvList.map((c) => c.toJson()).toList());
    await prefs.setString(_key, json);
  }

  Future<void> createCV() async {
    final cv = CVModel.empty();
    _cvList.insert(0, cv);
    _currentCV = cv;
    await _persist();
    notifyListeners();
  }

  Future<void> saveCV(CVModel cv) async {
    final updated = cv.copyWith(updatedAt: DateTime.now());
    final idx = _cvList.indexWhere((c) => c.id == cv.id);
    if (idx >= 0) {
      _cvList[idx] = updated;
    } else {
      _cvList.insert(0, updated);
    }
    _currentCV = updated;
    await _persist();
    notifyListeners();
  }

  Future<void> deleteCV(String id) async {
    _cvList.removeWhere((c) => c.id == id);
    if (_currentCV?.id == id) _currentCV = null;
    await _persist();
    notifyListeners();
  }

  Future<void> duplicateCV(CVModel cv) async {
    final newCV = cv.copyWith(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: '${cv.title} (Copy)',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _cvList.insert(0, newCV);
    await _persist();
    notifyListeners();
  }

  void selectCV(CVModel cv) {
    _currentCV = cv;
    notifyListeners();
  }

  void updateCurrentCV(CVModel cv) {
    _currentCV = cv;
    notifyListeners();
  }

  void updatePersonalInfo(PersonalInfo info) {
    if (_currentCV == null) return;
    _currentCV = _currentCV!.copyWith(personalInfo: info);
    notifyListeners();
  }

  void updateSummary(String summary) {
    if (_currentCV == null) return;
    _currentCV = _currentCV!.copyWith(summary: summary);
    notifyListeners();
  }

  void addWorkExperience(WorkExperience exp) {
    if (_currentCV == null) return;
    _currentCV = _currentCV!
        .copyWith(workExperiences: [..._currentCV!.workExperiences, exp]);
    notifyListeners();
  }

  void updateWorkExperience(WorkExperience exp) {
    if (_currentCV == null) return;
    _currentCV = _currentCV!.copyWith(
      workExperiences: _currentCV!.workExperiences
          .map((e) => e.id == exp.id ? exp : e)
          .toList(),
    );
    notifyListeners();
  }

  void removeWorkExperience(String id) {
    if (_currentCV == null) return;
    _currentCV = _currentCV!.copyWith(
      workExperiences:
          _currentCV!.workExperiences.where((e) => e.id != id).toList(),
    );
    notifyListeners();
  }

  void addEducation(Education edu) {
    if (_currentCV == null) return;
    _currentCV =
        _currentCV!.copyWith(educations: [..._currentCV!.educations, edu]);
    notifyListeners();
  }

  void updateEducation(Education edu) {
    if (_currentCV == null) return;
    _currentCV = _currentCV!.copyWith(
      educations:
          _currentCV!.educations.map((e) => e.id == edu.id ? edu : e).toList(),
    );
    notifyListeners();
  }

  void removeEducation(String id) {
    if (_currentCV == null) return;
    _currentCV = _currentCV!.copyWith(
      educations: _currentCV!.educations.where((e) => e.id != id).toList(),
    );
    notifyListeners();
  }

  void addSkill(Skill skill) {
    if (_currentCV == null) return;
    _currentCV = _currentCV!.copyWith(skills: [..._currentCV!.skills, skill]);
    notifyListeners();
  }

  void removeSkill(String id) {
    if (_currentCV == null) return;
    _currentCV = _currentCV!.copyWith(
      skills: _currentCV!.skills.where((s) => s.id != id).toList(),
    );
    notifyListeners();
  }

  void addProject(Project project) {
    if (_currentCV == null) return;
    _currentCV =
        _currentCV!.copyWith(projects: [..._currentCV!.projects, project]);
    notifyListeners();
  }

  void removeProject(String id) {
    if (_currentCV == null) return;
    _currentCV = _currentCV!.copyWith(
      projects: _currentCV!.projects.where((p) => p.id != id).toList(),
    );
    notifyListeners();
  }

  void addCertification(Certification cert) {
    if (_currentCV == null) return;
    _currentCV = _currentCV!
        .copyWith(certifications: [..._currentCV!.certifications, cert]);
    notifyListeners();
  }

  void removeCertification(String id) {
    if (_currentCV == null) return;
    _currentCV = _currentCV!.copyWith(
      certifications:
          _currentCV!.certifications.where((c) => c.id != id).toList(),
    );
    notifyListeners();
  }

  void addLanguage(Language lang) {
    if (_currentCV == null) return;
    _currentCV =
        _currentCV!.copyWith(languages: [..._currentCV!.languages, lang]);
    notifyListeners();
  }

  void removeLanguage(String id) {
    if (_currentCV == null) return;
    _currentCV = _currentCV!.copyWith(
      languages: _currentCV!.languages.where((l) => l.id != id).toList(),
    );
    notifyListeners();
  }

  void updateTemplate(String templateId) {
    if (_currentCV == null) return;
    _currentCV = _currentCV!.copyWith(templateId: templateId);
    notifyListeners();
  }

  void updateAccentColor(String color) {
    if (_currentCV == null) return;
    _currentCV = _currentCV!.copyWith(accentColor: color);
    notifyListeners();
  }
}
