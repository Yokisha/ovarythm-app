# Ovarythm

Ovarythm is a menstrual cycle tracking application that combines cycle prediction using machine learning with a chatbot designed to provide menstrual health information.

## Features

- Menstrual cycle tracking
- Period date prediction using an LSTM model
- Ovulation date estimation
- Chatbot for menstrual health questions
- English and Nepali chatbot responses
- User authentication and data storage using Firebase

## Technology Stack

**Frontend**
- Flutter and Dart
- Firebase Authentication
- Cloud Firestore
- Google Sign-In

**Backend**
- Python
- FastAPI
- TensorFlow and Keras
- NumPy, Pandas and Scikit-learn

**Chatbot**
- LangChain
- Hugging Face Sentence Transformers
- FAISS vector database

## Project Structure

```text
ovarythm-app/
├── backend/
│   ├── api.py
│   ├── periodchatbot_api.py
│   ├── finall.keras
│   ├── training_data.csv
│   └── requirements.txt
├── frontend/
│   ├── lib/
│   ├── assets/
│   ├── android/
│   ├── ios/
│   ├── web/
│   └── pubspec.yaml
├── .gitignore
└── README.md
```

## Getting Started

### 1. Backend Setup

Python 3.11 is recommended.

From the project root:

```bash
python3.11 -m venv backend/.venv
backend/.venv/bin/python -m pip install --upgrade pip
backend/.venv/bin/python -m pip install -r backend/requirements.txt
```

### 2. Run the Period Prediction API

```bash
backend/.venv/bin/python -m uvicorn backend.api:app --host 0.0.0.0 --port 8001
```

API documentation:

`http://127.0.0.1:8001/docs`

### 3. Run the Chatbot API

Open another terminal at the project root:

```bash
backend/.venv/bin/python -m uvicorn backend.periodchatbot_api:app --host 0.0.0.0 --port 8000
```

API documentation:

`http://127.0.0.1:8000/docs`

The chatbot uses a Hugging Face sentence-transformer model and a FAISS vector store.

### 4. Frontend Setup

Make sure Flutter is installed, then run:

```bash
cd frontend
flutter pub get
flutter run
```

## API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/` | Backend welcome endpoint |
| GET | `/test` | API test endpoint |
| POST | `/predict_period` | Predicts the next period |
| POST | `/chat` | Handles chatbot messages |

The prediction endpoints run on port `8001`, while the chatbot runs on port `8000`.

## Firebase Configuration

The application uses Firebase Authentication and Cloud Firestore.

Firebase configuration files are platform-specific. The iOS configuration is currently included in the project. The Android Firebase configuration is excluded until its Firebase project association is verified.

Add the correct platform configuration files before building the corresponding application.

Never commit Firebase Admin SDK private keys, service account credentials, or environment files.

## Machine Learning Model

The period prediction backend uses a trained LSTM model stored in `backend/finall.keras`.

The chatbot uses the question-and-answer dataset in `backend/training_data.csv`.

## Notes

- Start the backend APIs before using the corresponding frontend features.
- API URLs may need to be adjusted depending on the device or emulator.
- Keep credentials and private configuration files outside version control.

## Author

Yokisha Poudel
