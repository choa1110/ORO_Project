// import 'package:flutter/material.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:speech_to_text/speech_to_text.dart';
//
// class TranslationPage extends StatefulWidget {
//   const TranslationPage({super.key});
//
//   @override
//   State<TranslationPage> createState() => _TranslationPageState();
// }
//
// class _TranslationPageState extends State<TranslationPage> with TickerProviderStateMixin {
//   // --- 상태 관리 변수 ---
//   String recognizedText = ''; // 기존 transcribedText를 대체
//   late AnimationController _pulseController;
//   late Animation<double> _pulseAnimation;
//
//   // --- 실시간 음성 인식(STT) 변수 ---
//   final SpeechToText _speechToText = SpeechToText();
//   bool _speechEnabled = false;
//
//   @override
//   void initState() {
//     super.initState();
//     // 마이크 버튼 애니메이션 컨트롤러 초기화
//     _pulseController = AnimationController(
//       duration: const Duration(milliseconds: 1000),
//       vsync: this,
//     );
//     _pulseAnimation = Tween<double>(
//       begin: 1.0,
//       end: 1.15,
//     ).animate(CurvedAnimation(
//       parent: _pulseController,
//       curve: Curves.easeInOut,
//     ));
//
//     // 음성 인식 초기화 및 권한 요청
//     _initSpeech();
//   }
//
//   @override
//   void dispose() {
//     _pulseController.dispose();
//     _speechToText.cancel(); // 페이지 종료 시 리소스 정리
//     super.dispose();
//   }
//
//   // speech_to_text 초기화 및 마이크 권한 요청
//   void _initSpeech() async {
//     final status = await Permission.microphone.request();
//     if (status != PermissionStatus.granted) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('마이크 권한이 필요합니다. 앱 설정에서 권한을 허용해주세요.')),
//         );
//       }
//       if (status == PermissionStatus.permanentlyDenied) {
//         openAppSettings();
//       }
//       return;
//     }
//
//     _speechEnabled = await _speechToText.initialize();
//     if (mounted) {
//       setState(() {});
//     }
//   }
//
//   // 녹음(듣기) 시작
//   void _startListening() async {
//     if (!_speechEnabled) return;
//     setState(() {
//       recognizedText = ''; // 새로 시작할 때 이전 텍스트 초기화
//     });
//     _pulseController.repeat(reverse: true);
//
//     await _speechToText.listen(
//       onResult: (result) {
//         if (mounted) {
//           setState(() {
//             recognizedText = result.recognizedWords;
//           });
//         }
//       },
//       localeId: 'ko_KR', // 한국어 설정
//     );
//     if (mounted) {
//       setState(() {});
//     }
//   }
//
//   // 녹음(듣기) 중지
//   void _stopListening() async {
//     _pulseController.stop();
//     _pulseController.reset();
//     await _speechToText.stop();
//     if (mounted) {
//       setState(() {});
//     }
//     // TODO: 여기서 recognizedText를 번역 API로 전송하세요.
//   }
//
//   // 텍스트 초기화
//   void _clearText() {
//     setState(() {
//       recognizedText = '';
//       if (_speechToText.isListening) {
//         _stopListening();
//       }
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // isRecording 대신 _speechToText.isListening을 직접 사용
//     final isListening = _speechToText.isListening;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('번역하기'),
//         backgroundColor: Colors.green.shade600,
//         foregroundColor: Colors.white,
//         elevation: 0,
//       ),
//       body: Container(
//         width: MediaQuery.of(context).size.width,
//         height: MediaQuery.of(context).size.height,
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               '음성을 텍스트로 변환하기 위해 녹음하세요:',
//               style: const TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 20,
//               ),
//             ),
//             const SizedBox(height: 20),
//
//             // Transcribed Text Display
//             Container(
//               width: double.infinity,
//               height: 200,
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade50,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: Colors.green.shade200),
//                 boxShadow: const [
//                   BoxShadow(
//                     color: Color(0x1A9E9E9E),
//                     blurRadius: 10,
//                     offset: Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: SingleChildScrollView(
//                 // recognizedText와 isListening 상태에 따라 다른 텍스트 표시
//                 child: Text(
//                   recognizedText.isEmpty
//                       ? (isListening ? '듣고 있어요...' : '변환된 텍스트가 여기 표시됩니다...')
//                       : recognizedText,
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: recognizedText.isEmpty && !isListening
//                         ? Colors.grey.shade500
//                         : Colors.black,
//                   ),
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 40),
//
//             // Recording Button
//             Center(
//               child: Column(
//                 children: [
//                   AnimatedBuilder(
//                     animation: _pulseAnimation,
//                     builder: (context, child) {
//                       return Transform.scale(
//                         scale: isListening ? _pulseAnimation.value : 1.0,
//                         child: GestureDetector(
//                           // 탭하면 녹음 시작/중지 토글
//                           onTap: isListening ? _stopListening : _startListening,
//                           child: Container(
//                             width: 100,
//                             height: 100,
//                             decoration: BoxDecoration(
//                               shape: BoxShape.circle,
//                               color: isListening ? Colors.red.shade500 : Colors.green.shade500,
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: isListening
//                                       ? const Color(0x4DFF0000)
//                                       : const Color(0x4D00FF00),
//                                   blurRadius: 15,
//                                   offset: const Offset(0, 5),
//                                 ),
//                               ],
//                             ),
//                             child: Icon(
//                               // 녹음 상태에 따라 아이콘 변경
//                               isListening ? Icons.stop : Icons.mic,
//                               size: 40,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   Text(
//                     isListening ? '탭하여 녹음 중지' : '녹음하려면 탭하세요',
//                     style: TextStyle(
//                       color: Colors.grey.shade600,
//                       fontSize: 14,
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//                   ElevatedButton(
//                     onPressed: _clearText,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.grey.shade100,
//                       foregroundColor: Colors.grey.shade700,
//                       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     child: const Text('텍스트 지우기'),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//

import 'package:flutter/material.dart';
import 'package:my_app/services/auth_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:http/http.dart' as http; // http 임포트 추가
import 'package:path_provider/path_provider.dart'; // path_provider 임포트 추가

class TranslationPage extends StatefulWidget {
  const TranslationPage({super.key});

  @override
  State<TranslationPage> createState() => _TranslationPageState();
}

class _TranslationPageState extends State<TranslationPage> with TickerProviderStateMixin {
  // --- 상태 관리 변수 ---
  String correctedText ='';
  String statusText = '녹음하려면 탭하세요';
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  final AuthService authService = AuthService();
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool isRecording = false;

  @override
  void initState() {
    super.initState();
    // 마이크 버튼 애니메이션 컨트롤러 초기화
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.15,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _audioRecorder.dispose(); // 페이지 종료 시 리소스 정리
    super.dispose();
  }

  Future<void> _startRecording() async {
    if(await Permission.microphone.request() != PermissionStatus.granted){
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('녹음을 위해 마이크 권한이 필요합니다.')),
        );
      }
      return;
    }
    try {
      final dir = await getApplicationDocumentsDirectory();
      final path = '${dir.path}/translation_audio.m4a';

      await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc), path: path);

      setState(() {
        isRecording = true;
        statusText = '듣고 있어요...';
        correctedText = ''; //녹음 시작 시 이전 결과 초기화
        _pulseController.repeat(reverse: true);
      });
    } catch(e){
        if(mounted) setState(() => statusText = '녹음 시작 실패: $e');
    }
  }
  // 녹음 중지 및 파일 업로드
  Future<void> _stopRecordingAndUpload() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        isRecording = false;
        statusText = '분석 중... 잠시만 기다려주세요.';
        _pulseController.stop();
        _pulseController.reset();
      });

      if (path != null) {
        // 녹음된 파일을 서버로 업로드
        await _uploadAudio(path);
      }
    } catch (e) {
      if (mounted) setState(() => statusText = '녹음 중지 실패: $e');
    }
  }

  // 서버로 음성 파일 업로드하는 함수
  Future<void> _uploadAudio(String filePath) async {
    // TODO: 'YOUR_SERVER_ENDPOINT'를 실제 서버의 API 엔드포인트로 변경하세요.
    // 예: 'https://your-api.com/correct-sentence'
    final uri = Uri.parse('YOUR_SERVER_ENDPOINT/correct-sentence');
    final String? userId = await authService.getCurrentUserId();
    if (userId == null) {
      if (mounted) {
        setState(() => statusText = '오류: 사용자 정보를 찾을 수 없습니다. 다시 로그인 해주세요.');
      }
      return;
    }

    try {
      final request = http.MultipartRequest('POST', uri)
        ..files.add(await http.MultipartFile.fromPath(
          'audio', // 서버에서 받을 파일의 필드명
          filePath,
        ))
        ..fields['userId'] = userId; // 사용자 식별을 위한 ID 전송

      final response = await request.send();

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final correctedResult = responseBody; // 서버 응답이 최종 텍스트라고 가정

        setState(() {
          correctedText = correctedResult;
          statusText = '분석이 완료되었습니다.';
        });
      } else {
        setState(() {
          statusText = '분석 실패: 서버 오류 코드 ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        statusText = '전송 중 에러 발생: $e';
      });
    }
  }

  // 텍스트 초기화
  void _clearText() async {
    if (await _audioRecorder.isRecording()) {
      await _audioRecorder.stop();
    }
    setState(() {
      correctedText = '';
      statusText = '녹음하려면 탭하세요';
      isRecording = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('음성 교정하기'),
        backgroundColor: Colors.green.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '음성을 텍스트로 변환하고 교정합니다:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              height: 200,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
                boxShadow: const [ /* ... */ ],
              ),
              child: SingleChildScrollView(
                child: Text(
                  correctedText.isEmpty ? statusText : correctedText,
                  style: TextStyle(
                    fontSize: 16,
                    color: correctedText.isEmpty && !isRecording
                        ? Colors.grey.shade500
                        : Colors.black,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            Center(
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: isRecording ? _pulseAnimation.value : 1.0,
                        child: GestureDetector(
                          onTap: isRecording ? _stopRecordingAndUpload : _startRecording,
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isRecording ? Colors.red.shade500 : Colors.green.shade500,
                              boxShadow: const [ /* ... */ ],
                            ),
                            child: Icon(
                              isRecording ? Icons.stop : Icons.mic,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    statusText,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _clearText,
                    child: const Text('텍스트 지우기'),
                    // ... style
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}