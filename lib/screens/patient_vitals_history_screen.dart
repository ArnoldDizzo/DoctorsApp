import 'package:flutter/material.dart';

import '../models.dart';
import '../services/data_store.dart';
import 'enter_vitals_screen.dart';

class PatientVitalsHistoryScreen extends StatefulWidget {
  final Patient patient;
  final bool canAddVitals;

  const PatientVitalsHistoryScreen({
    super.key,
    required this.patient,
    this.canAddVitals = true,
  });

  @override
  State<PatientVitalsHistoryScreen> createState() =>
      _PatientVitalsHistoryScreenState();
}

class _PatientVitalsHistoryScreenState
    extends State<PatientVitalsHistoryScreen> {
  List<VitalsEntry> _entries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadVitals();
  }

  Future<void> _loadVitals() async {
    setState(() => _loading = true);
    final entries = DataStore.instance.getVitalsForPatient(widget.patient.id);
    setState(() {
      _entries = entries..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      _loading = false;
    });
  }

  Future<void> _addVitals() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EnterVitalsScreen(patient: widget.patient),
      ),
    );
    await _loadVitals();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.patient.name} - Vitals')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _entries.isEmpty
          ? const Center(child: Text('No vitals recorded yet.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _entries.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final vitals = _entries[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${vitals.timestamp.toLocal()}'.split('.').first,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text('Heart rate: ${vitals.heartRate} bpm'),
                        Text(
                          'Blood pressure: ${vitals.systolic}/${vitals.diastolic} mmHg',
                        ),
                        if (vitals.notes.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text('Notes: ${vitals.notes}'),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: widget.canAddVitals
          ? FloatingActionButton.extended(
              onPressed: _addVitals,
              icon: const Icon(Icons.add),
              label: const Text('Add vitals'),
            )
          : null,
    );
  }
}
