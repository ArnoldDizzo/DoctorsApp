import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';

/// A simple singleton in-memory data store that persists to SharedPreferences.
class DataStore {
  static const _storageKey = 'doctors_app_data';

  DataStore._();
  static final instance = DataStore._();

  final Map<String, AppUser> _users = {};
  final Map<String, Patient> _patients = {};
  final Map<String, List<VitalsEntry>> _vitalsByPatient = {};

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final json = jsonDecode(raw) as Map<String, dynamic>;
        _loadFromJson(json);
      } catch (_) {
        // Ignore, start fresh.
      }
    }

    // Ensure at least one default doctor exists.
    if (!_users.values.any((u) => u.role == UserRole.doctor)) {
      final defaultDoctor = AppUser(
        id: _generateId(),
        name: 'Doctor',
        email: 'doctor@local',
        role: UserRole.doctor,
      );
      _users[defaultDoctor.id] = defaultDoctor;
      await _save();
    }

    _initialized = true;
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_toJson()));
  }

  void _loadFromJson(Map<String, dynamic> json) {
    _users.clear();
    _patients.clear();
    _vitalsByPatient.clear();

    final usersJson = json['users'] as Map<String, dynamic>?;
    if (usersJson != null) {
      for (final entry in usersJson.entries) {
        _users[entry.key] = AppUser.fromJson(
          entry.value as Map<String, dynamic>,
        );
      }
    }

    final patientsJson = json['patients'] as Map<String, dynamic>?;
    if (patientsJson != null) {
      for (final entry in patientsJson.entries) {
        _patients[entry.key] = Patient.fromJson(
          entry.value as Map<String, dynamic>,
        );
      }
    }

    final vitalsJson = json['vitals'] as Map<String, dynamic>?;
    if (vitalsJson != null) {
      for (final entry in vitalsJson.entries) {
        final list = (entry.value as List<dynamic>)
            .map((e) => VitalsEntry.fromJson(e as Map<String, dynamic>))
            .toList();
        _vitalsByPatient[entry.key] = list;
      }
    }
  }

  Map<String, dynamic> _toJson() {
    return {
      'users': _users.map((key, value) => MapEntry(key, value.toJson())),
      'patients': _patients.map((key, value) => MapEntry(key, value.toJson())),
      'vitals': _vitalsByPatient.map(
        (key, value) => MapEntry(key, value.map((v) => v.toJson()).toList()),
      ),
    };
  }

  String _generateId() => DateTime.now().microsecondsSinceEpoch.toString();

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  AppUser? findUserByEmail(String email) {
    final norm = _normalizeEmail(email);
    try {
      return _users.values.firstWhere((u) => _normalizeEmail(u.email) == norm);
    } catch (_) {
      return null;
    }
  }

  Future<AppUser> createOrUpdateUser(AppUser user) async {
    _users[user.id] = user;
    await _save();
    return user;
  }

  Future<AppUser> ensureDoctorExists({
    required String name,
    required String email,
  }) async {
    final existing = findUserByEmail(email);
    if (existing != null && existing.role == UserRole.doctor) {
      return existing;
    }

    final doctor = AppUser(
      id: _generateId(),
      name: name,
      email: email,
      role: UserRole.doctor,
    );
    _users[doctor.id] = doctor;
    await _save();
    return doctor;
  }

  Future<Patient> addPatient({
    required String name,
    required String email,
  }) async {
    final normalizedEmail = _normalizeEmail(email);

    final existingUser = findUserByEmail(normalizedEmail);
    if (existingUser != null && existingUser.role != UserRole.patient) {
      throw StateError('Email already registered for a doctor');
    }

    final patientUser =
        existingUser ??
        AppUser(
          id: _generateId(),
          name: name,
          email: normalizedEmail,
          role: UserRole.patient,
        );

    _users[patientUser.id] = patientUser;

    // Keep patients map in sync for quick lookup.
    final patient = Patient(
      id: patientUser.id,
      name: name,
      email: normalizedEmail,
    );
    _patients[patient.id] = patient;

    await _save();
    return patient;
  }

  List<Patient> getAllPatients() => _patients.values.toList();

  List<VitalsEntry> getVitalsForPatient(String patientId) {
    // Return a copy so callers can sort/filter without mutating the internal list.
    return List<VitalsEntry>.from(_vitalsByPatient[patientId] ?? []);
  }

  Future<void> addVitals({
    required String patientId,
    required int heartRate,
    required int systolic,
    required int diastolic,
    String notes = '',
  }) async {
    final entry = VitalsEntry(
      id: _generateId(),
      patientId: patientId,
      timestamp: DateTime.now(),
      heartRate: heartRate,
      systolic: systolic,
      diastolic: diastolic,
      notes: notes,
    );

    final list = _vitalsByPatient.putIfAbsent(patientId, () => []);
    list.add(entry);
    await _save();
  }
}
