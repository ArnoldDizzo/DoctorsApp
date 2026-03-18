import 'package:flutter/material.dart';

import '../models.dart';
import 'login_screen.dart';
import 'patient_vitals_history_screen.dart';

class PatientHomeScreen extends StatelessWidget {
  final AppUser currentUser;

  const PatientHomeScreen({super.key, required this.currentUser});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Home'),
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
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Welcome, ${currentUser.name}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Text(
              'Email: ${currentUser.email}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.history),
              label: const Text('View vitals history'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PatientVitalsHistoryScreen(
                      patient: Patient(
                        id: currentUser.id,
                        name: currentUser.name,
                        email: currentUser.email,
                      ),
                      canAddVitals: false,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
