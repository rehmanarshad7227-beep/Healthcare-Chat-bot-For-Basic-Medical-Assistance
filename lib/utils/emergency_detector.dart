/// Emergency Detection Utility
/// Scans user messages for emergency-related keywords and returns
/// a warning message if a potential emergency is detected.
class EmergencyDetector {
  static final List<String> emergencyKeywords = [
    'chest pain',
    'difficulty breathing',
    'can\'t breathe',
    'cannot breathe',
    'unconscious',
    'stroke',
    'heart attack',
    'severe bleeding',
    'not breathing',
    'suicidal',
    'suicide',
    'overdose',
    'seizure',
    'choking',
    'severe allergic reaction',
    'anaphylaxis',
  ];

  /// Returns true if the message contains any emergency keyword
  static bool isEmergency(String message) {
    final lowerMsg = message.toLowerCase();
    for (final keyword in emergencyKeywords) {
      if (lowerMsg.contains(keyword)) {
        return true;
      }
    }
    return false;
  }

  /// Returns a standard emergency warning message
  static String getEmergencyMessage() {
    return '🚨 EMERGENCY WARNING 🚨\n\n'
        'Based on what you described, this could be a medical emergency. '
        'Please call your local emergency number immediately '
        '(e.g., 1122, 911, or your country\'s emergency line) '
        'or go to the nearest hospital right away.\n\n'
        'This app cannot provide emergency medical care.';
  }
}
