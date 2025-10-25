📝 MVP 개발 계획: 퀴즈 대답기 (Augmented Intelligence System)

1. 프로젝트 개요 및 목표

1.1. MVP 목표

음성 인식을 통해 질문을 서버로 전송하고, 서버의 LLM 판단 결과를 햅틱(진동)과 화면에 출력하는 최소 기능 파이프라인을 완성합니다.

1.2. 핵심 기능 정의

기능

설명

구현 상태

음성 입력 (STT)

사용자(나)의 발화를 실시간으로 인식하여 텍스트로 변환하고 서버로 전송

Flutter 패키지 활용

LLM 판단

서버에서 질문 텍스트를 LLM의 일반 지식에 기반하여 O/X 판단 (예: "4는 짝수인가?")

Python FastAPI 및 Gemini 2.5 Flash 활용

햅틱 출력

LLM의 판단 결과(O/X)에 따라 휴대폰 진동 패턴을 달리하여 출력

Flutter 진동 패키지 활용

정보 저장 (RAG)

MVP 범위에서 제외하며, LLM의 일반 지식 베이스를 활용함

제외

2. 기술 스택 및 환경

구성 요소

기술

프레임워크/라이브러리

클라이언트 (앱)

Dart

Flutter, speech_to_text, vibration, http

서버 (백엔드)

Python

FastAPI, google-genai SDK (Gemini 2.5 Flash 사용)

개발 환경

Windows 11, VSC

Python 가상 환경, Flutter SDK

3. 시스템 아키텍처 (MVP Flow)

graph TD
    A[Flutter App] -->|1. "듣기 시작" 클릭| B(Speech To Text Package);
    B -->|2. 음성 입력 감지| C(음성 → 텍스트 변환);
    C -->|3. 텍스트 (질문) 전송| D{FastAPI 서버};
    D -->|4. 질문 기반 프롬프트 생성| E[Gemini 2.5 Flash API Call];
    E -->|5. 결과 "O" or "X" 수신| D;
    D -->|6. JSON 응답 전송| A;
    A -->|7. 응답 기반으로 진동 제어| F[Haptic Feedback (1회/2회)];
    A -->|8. 응답 기반으로 화면 업데이트| G[UI: O / X 표시];


4. 클라이언트 개발 계획 (Flutter App)

4.1. UI/UX (빠른 구현)

메인 화면: 중앙에 '듣기 시작/중지' 버튼 하나와, 하단에 'O/X 결과 표시' 텍스트 위젯 하나만 배치합니다. (Scaffold, Center, ElevatedButton, Text 위젯 사용)

상태 관리: useState 또는 간단한 Provider를 사용하여 현재 상태(Idle, Listening, Processing, Result)를 관리하고 UI를 업데이트합니다.

4.2. STT 및 API 통신 구현

speech_to_text 패키지 설치 및 권한 설정:

Android Manifest 파일에 마이크 접근 권한을 추가합니다.

패키지를 초기화하고 '듣기 시작' 버튼에 연결합니다.

말 끊김 로직 활용:

패키지의 listen() 함수를 사용하여 연속적인 음성 인식을 시작합니다.

onResult 콜백에서 최종 텍스트가 확정되면(사용자가 말을 멈추면) 해당 텍스트를 추출합니다.

HTTP 통신:

추출된 질문 텍스트를 JSON 형태로 FastAPI 서버의 엔드포인트(예: /check_quiz)로 전송합니다.

4.3. 햅틱 피드백 구현

vibration 패키지 설치:

API 응답을 받은 후 즉시 진동 함수를 호출합니다.

진동 패턴 정의:

O (Yes/정답): 2회 짧은 진동 (예: vibrate(duration: 50, pause: 100, repeat: 2))

X (No/오답): 1회 긴 진동 (예: vibrate(duration: 300))

5. 서버 개발 계획 (Python FastAPI)

5.1. 서버 초기화 및 환경 설정

FastAPI 설치: pip install fastapi uvicorn

LLM SDK 설치: pip install google-genai (Gemini API 사용을 위해)

API Key 설정: 환경 변수에 LLM API 키를 안전하게 설정합니다. (.env fiile 제공됨)

5.2. 핵심 LLM 판단 로직 구현

엔드포인트 정의: POST 요청을 받는 /check_quiz 엔드포인트를 정의합니다.

입력: JSON 형식 {"question": "..."}

출력: JSON 형식 {"answer": "O"} 또는 {"answer": "X"}

LLM 모델 지정: gemini-2.5-flash 모델을 사용합니다.

프롬프트 엔지니어링 (일반 지식 기반 O/X 판단):

LLM에 보낼 프롬프트는 질문 텍스트만 포함합니다.

엄격한 시스템 지시: LLM에게 **"응답은 반드시 질문의 사실 여부를 판단하여 'O' 또는 'X' 둘 중 하나만 반환해야 하며, 다른 설명은 절대 추가하지 마세요. 답변은 당신의 일반 지식에 기반합니다."**라는 지시를 내립니다.

응답 직렬화/처리:

LLM API 호출 결과(string "O" 또는 "X")를 파싱하여, 클라이언트에 {"answer": "O"} 형태로 반환합니다.

6. 테스트 및 검증

단독 테스트 (서버): FastAPI 서버에 Postman이나 cURL로 임의의 **사실 판단 질문(예: "태평양은 대서양보다 더 넓다?", "지구는 평평하다?")**을 던져보고, LLM이 의도한 대로 'O' 또는 'X'를 정확히 반환하는지 테스트합니다.

연동 테스트 (클라이언트): Flutter 앱을 Android 에뮬레이터 또는 물리 장치에 실행합니다.

성공 케이스: 정답인 질문을 하고, O 응답(진동 2회)과 화면 표시를 확인합니다.

실패 케이스: 오답인 질문을 하고, X 응답(진동 1회)과 화면 표시를 확인합니다.

스트레스 테스트: 주변 소음이 있는 환경에서 음성 인식의 안정성을 간략히 확인합니다.

이 계획은 하드웨어 모듈이 없으므로, 햅틱 기능은 휴대폰 자체의 진동 기능으로 대체하여 '동작 방식'만 검증합니다.