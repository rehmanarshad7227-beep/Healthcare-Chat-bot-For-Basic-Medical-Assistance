import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/symptom_checker_logic.dart';
import '../utils/emergency_detector.dart';

class SymptomCheckerScreen extends StatefulWidget {
  const SymptomCheckerScreen({super.key});

  @override
  State<SymptomCheckerScreen> createState() => _SymptomCheckerScreenState();
}

class _SymptomCheckerScreenState extends State<SymptomCheckerScreen> {
  final Set<String> _selectedSymptoms = {};
  SymptomResult? _result;

  void _checkSymptoms() {
    // Check for emergency keywords in selected symptoms (e.g. shortness of breath)
    final combinedText = _selectedSymptoms.join(' ');
    if (EmergencyDetector.isEmergency(combinedText)) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('⚠️ Emergency Warning'),
          content: Text(EmergencyDetector.getEmergencyMessage()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }

    final result = SymptomChecker.checkSymptoms(_selectedSymptoms.toList());
    setState(() => _result = result);

    _saveToFirestore(result);
  }

  Future<void> _saveToFirestore(SymptomResult result) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('symptom_history')
          .add({
        'symptoms': _selectedSymptoms.toList(),
        'condition': result.condition,
        'recommendation': result.recommendation,
        'severity': result.severity,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Failed to save symptom check: $e');
    }
  }

  Color _severityColor(String severity) {
    switch (severity) {
      case 'High':
        return Colors.red;
      case 'Moderate':
        return Colors.orange;
      case 'Mild':
        return Colors.amber;
      case 'Low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Symptom Checker'),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select your symptoms:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: SymptomChecker.availableSymptoms.map((symptom) {
                  return CheckboxListTile(
                    title: Text(symptom),
                    value: _selectedSymptoms.contains(symptom),
                    onChanged: (checked) {
                      setState(() {
                        if (checked == true) {
                          _selectedSymptoms.add(symptom);
                        } else {
                          _selectedSymptoms.remove(symptom);
                        }
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                  );
                }).toList(),
              ),
            ),
            ElevatedButton(
              onPressed: _selectedSymptoms.isEmpty ? null : _checkSymptoms,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: Colors.orange,
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Check Symptoms',
                  style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
            if (_result != null) ...[
              const SizedBox(height: 16),
              Card(
                color: _severityColor(_result!.severity).withValues(alpha: 0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: _severityColor(_result!.severity),
                    width: 1.5,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info,
                              color: _severityColor(_result!.severity)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _result!.condition,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ),
                          Chip(
                            label: Text(_result!.severity,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 11)),
                            backgroundColor: _severityColor(_result!.severity),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(_result!.description),
                      const SizedBox(height: 8),
                      Text(
                        'Recommendation:',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _severityColor(_result!.severity)),
                      ),
                      const SizedBox(height: 4),
                      Text(_result!.recommendation),
                      const SizedBox(height: 8),
                      const Text(
                        '⚠️ This is not a medical diagnosis. Consult a doctor for accurate evaluation.',
                        style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
