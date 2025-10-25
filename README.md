# Quiz Answerer (Augmented Intelligence System)

This is an MVP application that uses voice recognition to capture questions, sends them to a server for LLM processing, and provides haptic feedback and visual output based on the O/X answer.

## Architecture

```
graph TD
    A[Flutter App] -->|1. "듣기 시작" 클릭| B(Speech To Text Package);
    B -->|2. 음성 입력 감지| C(음성 → 텍스트 변환);
    C -->|3. 텍스트 (질문) 전송| D{FastAPI 서버};
    D -->|4. 질문 기반 프롬프트 생성| E[Gemini 2.5 Flash API Call];
    E -->|5. 결과 "O" or "X" 수신| D;
    D -->|6. JSON 응답 전송| A;
    A -->|7. 응답 기반으로 진동 제어| F[Haptic Feedback (1회/2회)];
    A -->|8. 응답 기반으로 화면 업데이트| G[UI: O / X 표시];
```

## Setup Instructions

### 1. Backend Setup (Python FastAPI Server)

1. Navigate to the server directory:
```bash
cd server
```

2. Install dependencies:
```bash
pip install -r requirements.txt
```

3. Make sure your `.env` file contains the Gemini API key:
```
GEMINI_API_KEY=your_actual_api_key_here
```

4. Start the server:
```bash
python -m uvicorn main:app --host 0.0.0.0 --port 8000
```

### 2. Frontend Setup (Flutter App)

1. Navigate to the project root:
```bash
cd ..
```

2. Get Flutter dependencies:
```bash
flutter pub get
```

3. For Android (recommended for full functionality):
   - Connect an Android device or start an Android emulator
   - Run the app:
```bash
flutter run -d android
```

Note: The speech_to_text plugin works best on mobile devices. Windows desktop support may be limited.

## Features

- **Voice Recognition**: Capture voice questions using the speech_to_text package
- **LLM Processing**: Send questions to FastAPI server for Gemini 2.5 Flash processing
- **O/X Judgment**: Get O (correct) or X (incorrect) answers based on LLM's general knowledge
- **Haptic Feedback**: Different vibration patterns for O (2 short) vs X (1 long) answers
- **Visual Feedback**: Large O/X display showing the result

## Project Structure

```
answeron/
├── lib/
│   └── main.dart          # Flutter app with UI and logic
├── android/
│   └── app/
│       └── src/
│           └── main/
│               └── AndroidManifest.xml  # Contains microphone permission
├── server/
│   ├── main.py           # FastAPI server with Gemini integration
│   ├── requirements.txt  # Python dependencies
│   └── test_client.py    # Simple test client
├── .env                  # Gemini API key
└── pubspec.yaml          # Flutter dependencies
```

## Testing the Backend

You can test the server directly using the test client:

```bash
cd server
python test_client.py
```

Or with curl:

```bash
curl -X POST "http://localhost:8000/check_quiz" \
  -H "Content-Type: application/json" \
  -d '{"question": "4는 짝수인가?"}'
```

## Notes

- The application is specifically designed for mobile devices to leverage haptic feedback
- The speech recognition is optimized for Korean questions
- Make sure your Android device has microphone permissions enabled for the app
- For Android emulator, use `http://10.0.2.2:8000` as the server address

## Troubleshooting Windows Build Issues

If you encounter CMake-related build errors on Windows, try these solutions:

### 1. Clean Build Cache (Try First)
```bash
# Clean Flutter
flutter clean

# Then try running again
flutter run -d windows
```

### 2. Verify Visual Studio Build Tools
Make sure you have the **"Desktop development with C++"** workload installed via Visual Studio Installer, including:
- MSVC v143 - VS 2022 C++ x64/x86 build tools
- Windows 10/11 SDK
- C++ CMake tools for Windows

### 3. Run with Administrator Privileges
Run PowerShell or Command Prompt as Administrator when building:

```bash
flutter run -d windows
```

### 4. Update Flutter Dependencies
```bash
flutter upgrade
flutter pub upgrade
```

Note: The primary target for this application is Android devices where the full functionality (voice input, haptic feedback) works optimally.