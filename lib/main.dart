import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:vibration/vibration.dart';

void main() {
  runApp(const QuizApp());
}

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quiz Answerer',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const QuizScreen(),
    );
  }
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  String _status = '대기 중'; // Idle state
  String _result = ''; // O/X result
  bool _isListening = false; // Listening state
  final stt.SpeechToText _speech = stt.SpeechToText();
  String _currentQuestion = '';

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  void _initSpeech() async {
    bool available = await _speech.initialize(
      onError: (error) => _onSpeechError(error),
      onStatus: (status) => _onSpeechStatus(status),
    );
    
    if (!available) {
      setState(() {
        _status = '음성 인식을 사용할 수 없습니다';
      });
    }
  }

  void _onSpeechError(dynamic error) {
    setState(() {
      _status = '음성 인식 오류: $error';
    });
  }

  void _onSpeechStatus(String status) {
    if (status == 'notListening') {
      // If speech recognition stopped but we were still in listening state
      if (_isListening) {
        _stopListening();
      }
    }
  }

  void _toggleListening() async {
    if (_isListening) {
      _stopListening();
    } else {
      _startListening();
    }
  }

  void _startListening() {
    _speech.listen(
      onResult: (result) {
        setState(() {
          _currentQuestion = result.recognizedWords;
          _status = '인식 중: $_currentQuestion';
          
          // If speech is finalized and we have a question, send to server
          if (result.finalResult) {
            _sendQuestionToServer(_currentQuestion);
            _stopListening();
          }
        });
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      cancelOnError: true,
      partialResults: true,
    );
    
    setState(() {
      _isListening = true;
      _status = '듣는 중...';
    });
  }

  void _stopListening() {
    _speech.stop();
    setState(() {
      _isListening = false;
      if (_status != '처리 중...' && !_status.contains('오류')) {
        _status = '질문 처리 중...';
      }
    });
  }

  void _sendQuestionToServer(String question) async {
    setState(() {
      _status = '서버로 전송 중...';
    });

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/check_quiz'), // Android emulator uses 10.0.2.2 for localhost
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'question': question,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final String answer = data['answer'];
        
        setState(() {
          _result = answer;
          _status = '결과: $answer';
        });
        
        // Trigger haptic feedback
        _provideHapticFeedback(answer);
      } else {
        setState(() {
          _status = '서버 오류: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _status = '네트워크 오류: $e';
      });
    }
  }

  void _provideHapticFeedback(String answer) async {
    // Check if vibration is supported
    bool? hasVibratorResult = await Vibration.hasVibrator();
    bool hasVibrator = hasVibratorResult ?? false;
    
    bool? hasAmplitudeControlResult = await Vibration.hasAmplitudeControl();
    bool hasAmplitudeControl = hasAmplitudeControlResult ?? false;

    if (hasVibrator) {
      if (answer == 'O') {
        // 2 short vibrations for correct answer
        if (hasAmplitudeControl) {
          await Vibration.vibrate(duration: 100);
          await Future.delayed(const Duration(milliseconds: 100));
          await Vibration.vibrate(duration: 100);
        } else {
          // Fallback for devices without amplitude control
          await Vibration.vibrate();
          await Future.delayed(const Duration(milliseconds: 100));
          await Vibration.vibrate();
        }
      } else if (answer == 'X') {
        // 1 long vibration for incorrect answer
        if (hasAmplitudeControl) {
          await Vibration.vibrate(duration: 300);
        } else {
          // Fallback for devices without amplitude control
          await Vibration.vibrate(duration: 500);
        }
      }
    }
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('퀴즈 대답기'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // Status display
            Container(
              margin: const EdgeInsets.only(bottom: 30),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey, width: 1),
                borderRadius: BorderRadius.circular(10),
                color: Colors.grey[100],
              ),
              child: Text(
                _status,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            
            // Large O/X result display
            Container(
              width: 200,
              height: 200,
              margin: const EdgeInsets.only(bottom: 50),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _result == 'O' ? Colors.green : _result == 'X' ? Colors.red : Colors.grey,
                  width: 3,
                ),
                borderRadius: BorderRadius.circular(20),
                color: _result == 'O' ? Colors.green[100] : _result == 'X' ? Colors.red[100] : Colors.grey[100],
              ),
              child: Center(
                child: Text(
                  _result,
                  style: TextStyle(
                    fontSize: 100,
                    fontWeight: FontWeight.bold,
                    color: _result == 'O' ? Colors.green : _result == 'X' ? Colors.red : Colors.grey,
                  ),
                ),
              ),
            ),
            
            // Listen button
            ElevatedButton(
              onPressed: _toggleListening,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                backgroundColor: _isListening ? Colors.red : Colors.blue,
                shape: const CircleBorder(),
                minimumSize: const Size(120, 120),
              ),
              child: Text(
                _isListening ? '중지' : '듣기',
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            const Text(
              '버튼을 누르고 질문을 말하세요',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}