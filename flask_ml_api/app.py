"""
app.py
Flask API that loads the trained ML model and serves symptom predictions.

Run with:
    python app.py

The API will be available at http://127.0.0.1:5000/predict
For a real Android device, run on your local network IP and update the
Flutter app's base URL accordingly (e.g. http://192.168.1.X:5000).
"""

from flask import Flask, request, jsonify
import pickle
import pandas as pd

app = Flask(__name__)

# Load the trained model and feature columns
with open('model.pkl', 'rb') as f:
    saved = pickle.load(f)
    model = saved['model']
    columns = saved['columns']

# Simple disease -> recommendation mapping
RECOMMENDATIONS = {
    'Flu': 'Rest, stay hydrated, monitor temperature, and take fever reducers if needed. '
           'See a doctor if symptoms persist beyond 5 days.',
    'Common Cold': 'Rest, drink warm fluids, and use saline nasal spray. '
                    'Usually resolves within a week.',
    'COVID-19': 'Isolate, consider testing, monitor oxygen levels, '
                'and consult a doctor promptly.',
    'Dengue': 'Seek medical attention for blood tests. Stay hydrated and '
              'avoid aspirin/ibuprofen.',
    'Migraine': 'Rest in a dark quiet room, stay hydrated, and consider '
                'over-the-counter pain relief.',
    'Gastroenteritis': 'Stay hydrated with ORS, eat light foods, and rest. '
                       'See a doctor if symptoms persist beyond 2 days.',
    'Asthma': 'Use prescribed inhalers and avoid triggers. Seek emergency '
              'care if breathing difficulty is severe.',
}


@app.route('/', methods=['GET'])
def home():
    return jsonify({
        'status': 'running',
        'message': 'Symptom Prediction API is active.',
        'expected_features': columns
    })


@app.route('/predict', methods=['POST'])
def predict():
    """
    Expects JSON body like:
    {
        "fever": 1, "cough": 1, "headache": 0, "sore_throat": 0,
        "body_ache": 1, "fatigue": 1, "runny_nose": 0, "nausea": 0,
        "vomiting": 0, "diarrhea": 0, "joint_pain": 0, "skin_rash": 0,
        "loss_of_smell": 0, "shortness_of_breath": 0
    }
    Any missing symptom keys default to 0.
    """
    try:
        data = request.get_json(force=True)

        # Build feature vector in the correct column order
        input_data = {col: data.get(col, 0) for col in columns}
        input_df = pd.DataFrame([input_data])

        # Predict disease
        prediction = model.predict(input_df)[0]

        # Get prediction probability/confidence
        probabilities = model.predict_proba(input_df)[0]
        confidence = round(max(probabilities) * 100, 2)

        recommendation = RECOMMENDATIONS.get(
            prediction,
            'Please consult a healthcare professional for further evaluation.'
        )

        return jsonify({
            'success': True,
            'predicted_disease': prediction,
            'confidence': f'{confidence}%',
            'recommendation': recommendation
        })

    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 400


if __name__ == '__main__':
    # host='0.0.0.0' allows access from your phone on the same network
    app.run(host='0.0.0.0', port=5000, debug=True)
