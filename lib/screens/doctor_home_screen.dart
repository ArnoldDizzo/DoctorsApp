import 'package:flutter/material.dart';

import '../models.dart';
import '../services/data_store.dart';
import 'add_patient_screen.dart';
import 'login_screen.dart';
import 'patient_vitals_history_screen.dart';

class DoctorHomeScreen extends StatefulWidget {
  final AppUser currentUser;

  const DoctorHomeScreen({super.key, required this.currentUser});

  @override
  State<DoctorHomeScreen> createState() => _DoctorHomeScreenState();
}

class _DoctorHomeScreenState extends State<DoctorHomeScreen> {
  List<Patient> _patients = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  Future<void> _loadPatients() async {
    setState(() => _isLoading = true);
    final patients = DataStore.instance.getAllPatients();
    setState(() {
      _patients = patients;
      _isLoading = false;
    });
  }

  Future<void> _addPatient() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AddPatientScreen()));
    await _loadPatients();
  }

  void _openPatient(Patient patient) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            PatientVitalsHistoryScreen(patient: patient, canAddVitals: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Home'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: _loadPatients,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _patients.isEmpty
          ? const Center(
              child: Text('No patients yet. Add one to get started.'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _patients.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final patient = _patients[index];
                return ListTile(
                  title: Text(patient.name),
                  subtitle: Text(patient.email),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openPatient(patient),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add),
        label: const Text('Add patient'),
        onPressed: _addPatient,
      ),
    );
  }
}
