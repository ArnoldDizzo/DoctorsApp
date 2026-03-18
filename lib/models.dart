enum UserRole { doctor, patient }

/// Represents a user who can log into the app.
///
/// Doctors and patients are both represented as [AppUser], but the app uses the
/// [role] to decide what functionality they can access.
class AppUser {
  final String id;
  final String name;
  final String email;
  final UserRole role;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  AppUser copyWith({String? id, String? name, String? email, UserRole? role}) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email, 'role': role.name};
  }

  static AppUser fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: UserRole.values.firstWhere(
        (r) => r.name == json['role'],
        orElse: () => UserRole.patient,
      ),
    );
  }
}

/// A patient is tracked by a doctor. In this simple model, the patient is also
/// an [AppUser] of role [UserRole.patient].
class Patient {
  final String id;
  final String name;
  final String email;

  Patient({required this.id, required this.name, required this.email});

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email};
  }

  static Patient fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
    );
  }
}

/// A single vitals entry for a patient.
class VitalsEntry {
  final String id;
  final String patientId;
  final DateTime timestamp;
  final int heartRate;
  final int systolic;
  final int diastolic;
  final String notes;

  VitalsEntry({
    required this.id,
    required this.patientId,
    required this.timestamp,
    required this.heartRate,
    required this.systolic,
    required this.diastolic,
    this.notes = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'timestamp': timestamp.toIso8601String(),
      'heartRate': heartRate,
      'systolic': systolic,
      'diastolic': diastolic,
      'notes': notes,
    };
  }

  static VitalsEntry fromJson(Map<String, dynamic> json) {
    return VitalsEntry(
      id: json['id'] as String,
      patientId: json['patientId'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      heartRate: json['heartRate'] as int,
      systolic: json['systolic'] as int,
      diastolic: json['diastolic'] as int,
      notes: json['notes'] as String? ?? '',
    );
  }
}
