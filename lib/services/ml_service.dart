import 'dart:convert';
import 'package:http/http.dart' as http;

/// OPTIONAL: Service to call the Flask ML API for symptom prediction.
/// Only use this if you set up the Flask backend (see flask_ml_api folder).
///
/// IMPORTANT:
/// - If testing on an Android EMULATOR, use: http://10.0.2.2:5000
/// - If testing on a REAL DEVICE, use your computer's local IP, e.g.
///   http://192.168.1.50:5000 (computer and phone must be on same Wi-Fi)
class MLService {
  static const String _baseUrl = 'http://10.0.2.2:5000';

  /// Sends a map of symptoms (0 or 1) to the Flask API and returns
  /// the predicted disease + recommendation.
  static Future<Map<String, dynamic>> predictDisease(
      Map<String, int> symptoms) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/predict'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(symptoms),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          'success': false,
          'error': 'Server returned ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Could not connect to ML server: $e',
      };
    }
  }
}

/// Example usage in symptom checker screen:
///
/// final symptomMap = {
///   'fever': 1, 'cough': 1, 'headache': 0, 'sore_throat': 0,
///   'body_ache': 1, 'fatigue': 1, 'runny_nose': 0, 'nausea': 0,
///   'vomiting': 0, 'diarrhea': 0, 'joint_pain': 0, 'skin_rash': 0,
///   'loss_of_smell': 0, 'shortness_of_breath': 0,
/// };
/// final result = await MLService.predictDisease(symptomMap);
/// print(result['predicted_disease']);
/// print(result['recommendation']);
