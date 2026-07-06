"""
train_model.py
Trains a Decision Tree classifier on symptom data and saves it as model.pkl
Run this once before starting the Flask API:
    python train_model.py
"""

import pandas as pd
from sklearn.tree import DecisionTreeClassifier
from sklearn.model_selection import train_test_split
from sklearn.metrics import accuracy_score
import pickle

# Load dataset
df = pd.read_csv('symptoms_dataset.csv')

# Features = all symptom columns, Target = disease
X = df.drop('disease', axis=1)
y = df['disease']

# Train-test split
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42
)

# Train Decision Tree model
model = DecisionTreeClassifier(max_depth=6, random_state=42)
model.fit(X_train, y_train)

# Evaluate
predictions = model.predict(X_test)
accuracy = accuracy_score(y_test, predictions)
print(f"Model trained successfully. Test Accuracy: {accuracy * 100:.2f}%")

# Save model and feature column order
with open('model.pkl', 'wb') as f:
    pickle.dump({'model': model, 'columns': list(X.columns)}, f)

print("Model saved as model.pkl")
print("Feature columns (order matters for predictions):")
print(list(X.columns))
