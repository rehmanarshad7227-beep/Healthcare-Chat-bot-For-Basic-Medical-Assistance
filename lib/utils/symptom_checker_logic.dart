/// Rule-Based Symptom Checker
/// Simple if-else / scoring logic mapping symptom combinations to
/// possible conditions and recommendations.
class SymptomChecker {
  /// All available symptoms shown as checkboxes in the UI
  static final List<String> availableSymptoms = [
    'Fever',
    'Cough',
    'Headache',
    'Sore Throat',
    'Body Ache',
    'Fatigue',
    'Runny Nose',
    'Nausea',
    'Vomiting',
    'Diarrhea',
    'Joint Pain',
    'Skin Rash',
    'Loss of Smell/Taste',
    'Shortness of Breath',
    'High Fever (>102°F)',
    'Abdominal Pain',
  ];

  /// Returns a result containing possible condition + recommendation
  static SymptomResult checkSymptoms(List<String> selectedSymptoms) {
    final symptoms = selectedSymptoms.map((s) => s.toLowerCase()).toList();

    bool has(String s) => symptoms.contains(s.toLowerCase());

    // --- Rule-based scoring ---

    // Flu / Common Cold
    if (has('Fever') && has('Cough') && has('Body Ache') && has('Fatigue')) {
      return SymptomResult(
        condition: 'Possible Flu (Influenza)',
        description: 'Your symptoms are commonly associated with the flu.',
        recommendation:
            'Rest, stay hydrated, and monitor your temperature. '
            'Take over-the-counter fever reducers if needed. '
            'If symptoms worsen or persist beyond 4-5 days, consult a doctor.',
        severity: 'Moderate',
      );
    }

    // Common Cold
    if (has('Runny Nose') && has('Sore Throat') && has('Cough')) {
      return SymptomResult(
        condition: 'Possible Common Cold',
        description: 'These symptoms typically indicate a common cold.',
        recommendation:
            'Rest, drink warm fluids, use saline nasal spray. '
            'Usually resolves within a week. See a doctor if it worsens.',
        severity: 'Mild',
      );
    }

    // COVID-like
    if (has('Fever') && has('Cough') && has('Loss of Smell/Taste')) {
      return SymptomResult(
        condition: 'Possible Viral Infection (e.g., COVID-19)',
        description: 'Loss of smell/taste with fever and cough may indicate '
            'a viral respiratory infection.',
        recommendation:
            'Consider taking a COVID-19 test, isolate yourself, '
            'and consult a doctor. Monitor oxygen levels if possible.',
        severity: 'Moderate',
      );
    }

    // Dengue-like
    if (has('High Fever (>102°F)') && has('Joint Pain') && has('Skin Rash')) {
      return SymptomResult(
        condition: 'Possible Dengue Fever',
        description: 'High fever with joint pain and rash can indicate dengue.',
        recommendation:
            'Seek medical attention promptly for blood tests (CBC/platelet count). '
            'Stay hydrated and avoid aspirin/ibuprofen.',
        severity: 'High',
      );
    }

    // Gastroenteritis
    if (has('Nausea') && has('Vomiting') && has('Diarrhea')) {
      return SymptomResult(
        condition: 'Possible Gastroenteritis (Stomach Flu)',
        description: 'These symptoms suggest a digestive infection.',
        recommendation:
            'Stay hydrated with oral rehydration solutions (ORS), '
            'eat light foods, and rest. See a doctor if symptoms persist beyond 2 days '
            'or you notice signs of dehydration.',
        severity: 'Moderate',
      );
    }

    // Migraine / Tension Headache
    if (has('Headache') && has('Nausea') && symptoms.length <= 3) {
      return SymptomResult(
        condition: 'Possible Migraine or Tension Headache',
        description: 'Headache combined with nausea can indicate a migraine.',
        recommendation:
            'Rest in a quiet, dark room, stay hydrated, and consider '
            'over-the-counter pain relief. If headaches are frequent or severe, '
            'consult a doctor.',
        severity: 'Mild',
      );
    }

    // Respiratory distress (should already be caught by emergency detector too)
    if (has('Shortness of Breath')) {
      return SymptomResult(
        condition: 'Possible Respiratory Issue',
        description: 'Shortness of breath can have multiple causes, '
            'some of which are serious.',
        recommendation:
            'If breathing difficulty is severe or sudden, seek emergency care '
            'immediately. Otherwise, consult a doctor soon for evaluation.',
        severity: 'High',
      );
    }

    // Abdominal pain alone
    if (has('Abdominal Pain')) {
      return SymptomResult(
        condition: 'Possible Digestive Issue',
        description: 'Abdominal pain can result from indigestion, gas, '
            'or other digestive conditions.',
        recommendation:
            'Monitor the pain location and intensity. If severe, persistent, '
            'or accompanied by fever/vomiting, see a doctor promptly.',
        severity: 'Moderate',
      );
    }

    // Default - mild/general symptoms
    if (symptoms.isNotEmpty) {
      return SymptomResult(
        condition: 'General Mild Symptoms',
        description: 'Your symptoms don\'t strongly match a specific pattern '
            'in our system.',
        recommendation:
            'Monitor your symptoms for 24-48 hours. Rest, stay hydrated, '
            'and eat well. If symptoms worsen, persist, or new symptoms appear, '
            'consult a healthcare professional.',
        severity: 'Low',
      );
    }

    // No symptoms selected
    return SymptomResult(
      condition: 'No Symptoms Selected',
      description: 'Please select at least one symptom.',
      recommendation: 'Select your symptoms from the list above to get a result.',
      severity: 'None',
    );
  }
}

class SymptomResult {
  final String condition;
  final String description;
  final String recommendation;
  final String severity; // None, Low, Mild, Moderate, High

  SymptomResult({
    required this.condition,
    required this.description,
    required this.recommendation,
    required this.severity,
  });
}
