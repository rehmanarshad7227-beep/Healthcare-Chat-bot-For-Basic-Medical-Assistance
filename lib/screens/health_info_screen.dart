import 'package:flutter/material.dart';

class HealthInfoScreen extends StatelessWidget {
  const HealthInfoScreen({super.key});

  static final List<Map<String, String>> _diseases = [
    {
      'title': 'Diabetes',
      'icon': '🩸',
      'description':
          'A chronic condition affecting how your body turns food into energy. '
              'Main symptoms include excessive thirst, frequent urination, fatigue, '
              'and blurred vision.',
      'prevention':
          'Maintain a healthy diet, exercise regularly, monitor blood sugar levels, '
              'and avoid excessive sugar intake.',
    },
    {
      'title': 'Dengue Fever',
      'icon': '🦟',
      'description':
          'A mosquito-borne viral infection causing high fever, severe headache, '
              'joint/muscle pain, and skin rash.',
      'prevention':
          'Eliminate stagnant water, use mosquito repellents, wear protective clothing, '
              'and use mosquito nets while sleeping.',
    },
    {
      'title': 'Influenza (Flu)',
      'icon': '🤧',
      'description':
          'A contagious respiratory illness caused by influenza viruses, '
              'with symptoms like fever, cough, sore throat, and body aches.',
      'prevention':
          'Get an annual flu vaccine, wash hands frequently, avoid close contact '
              'with sick individuals, and maintain good hygiene.',
    },
    {
      'title': 'Hypertension (High Blood Pressure)',
      'icon': '❤️',
      'description':
          'A condition where blood pressure is consistently too high, often '
              'with no symptoms but increasing risk of heart disease and stroke.',
      'prevention':
          'Reduce salt intake, exercise regularly, manage stress, limit alcohol, '
              'and monitor blood pressure regularly.',
    },
    {
      'title': 'Asthma',
      'icon': '🫁',
      'description':
          'A condition affecting the airways, causing wheezing, shortness of breath, '
              'chest tightness, and coughing.',
      'prevention':
          'Avoid known triggers (dust, smoke, allergens), use prescribed inhalers, '
              'and have an asthma action plan.',
    },
    {
      'title': 'Mental Health - Anxiety & Depression',
      'icon': '🧠',
      'description':
          'Common mental health conditions affecting mood, thinking, and daily '
              'functioning. Symptoms include persistent sadness, worry, or loss of interest.',
      'prevention':
          'Practice mindfulness, maintain social connections, exercise regularly, '
              'get adequate sleep, and seek professional help when needed.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Information'),
        backgroundColor: Colors.purple,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _diseases.length,
        itemBuilder: (context, index) {
          final disease = _diseases[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ExpansionTile(
              leading: Text(disease['icon']!, style: const TextStyle(fontSize: 28)),
              title: Text(disease['title']!,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Description:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(disease['description']!),
                      const SizedBox(height: 12),
                      const Text('Prevention & Care:',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.purple)),
                      const SizedBox(height: 4),
                      Text(disease['prevention']!),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
