import 'package:flutter/material.dart';

import '../models.dart';
import '../services/data_store.dart';

class EnterVitalsScreen extends StatefulWidget {
  final Patient patient;

  const EnterVitalsScreen({super.key, required this.patient});

  @override
  State<EnterVitalsScreen> createState() => _EnterVitalsScreenState();
}

class _EnterVitalsScreenState extends State<EnterVitalsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _heartRateController = TextEditingController();
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    _heartRateController.dispose();
    _systolicController.dispose();
    _diastolicController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    await DataStore.instance.addVitals(
      patientId: widget.patient.id,
      heartRate: int.parse(_heartRateController.text),
      systolic: int.parse(_systolicController.text),
      diastolic: int.parse(_diastolicController.text),
      notes: _notesController.text.trim(),
    );

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  String? _validateNumber(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter $label';
    }
    final parsed = int.tryParse(value);
    if (parsed == null) {
      return 'Enter a valid number';
    }
    if (parsed <= 0) {
      return 'Enter a value greater than 0';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enter Vitals')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                'Patient: ${widget.patient.name}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _heartRateController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Heart rate (bpm)'),
                validator: (value) => _validateNumber(value, 'heart rate'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _systolicController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Systolic (mmHg)'),
                validator: (value) => _validateNumber(value, 'systolic pressure'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _diastolicController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Diastolic (mmHg)'),
                validator: (value) => _validateNumber(value, 'diastolic pressure'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'Notes (optional)'),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save vitals'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
