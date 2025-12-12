// import 'package:flutter/material.dart';
// import 'package:my_app/services/auth_service.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:record/record.dart';
// import 'package:http/http.dart' as http; // http 임포트 추가
// import 'package:path_provider/path_provider.dart'; // path_provider 임포트 추가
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
//   String correctedText ='';
//   String statusText = '녹음하려면 탭하세요';
//   late AnimationController _pulseController;
//   late Animation<double> _pulseAnimation;
//   final AuthService authService = AuthService();
//   final AudioRecorder _audioRecorder = AudioRecorder();
//   bool isRecording = false;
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
//   }
//
//   @override
//   void dispose() {
//     _pulseController.dispose();
//     _audioRecorder.dispose(); // 페이지 종료 시 리소스 정리
//     super.dispose();
//   }
//
//   Future<void> _startRecording() async {
//     if(await Permission.microphone.request() != PermissionStatus.granted){
//       if(mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('녹음을 위해 마이크 권한이 필요합니다.')),
//         );
//       }
//       return;
//     }
//     try {
//       final dir = await getApplicationDocumentsDirectory();
//       final path = '${dir.path}/translation_audio.m4a';
//
//       await _audioRecorder.start(
//           const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
//
//       setState(() {
//         isRecording = true;
//         statusText = '듣고 있어요...';
//         correctedText = ''; //녹음 시작 시 이전 결과 초기화
//         _pulseController.repeat(reverse: true);
//       });
//     } catch(e){
//         if(mounted) setState(() => statusText = '녹음 시작 실패: $e');
//     }
//   }
//   // 녹음 중지 및 파일 업로드
//   Future<void> _stopRecordingAndUpload() async {
//     try {
//       final path = await _audioRecorder.stop();
//       setState(() {
//         isRecording = false;
//         statusText = '분석 중... 잠시만 기다려주세요.';
//         _pulseController.stop();
//         _pulseController.reset();
//       });
//
//       if (path != null) {
//         // 녹음된 파일을 서버로 업로드
//         await _uploadAudio(path);
//       }
//     } catch (e) {
//       if (mounted) setState(() => statusText = '녹음 중지 실패: $e');
//     }
//   }
//
//   // 서버로 음성 파일 업로드하는 함수
//   Future<void> _uploadAudio(String filePath) async {
//     // 예: 'https://your-api.com/correct-sentence'
//     final uri = Uri.parse('$serverBaseUrl/analyze-pronunciation');
//     final String? userId = await authService.getCurrentUserId();
//     if (userId == null) {
//       if (mounted) {
//         setState(() => statusText = '오류: 사용자 정보를 찾을 수 없습니다. 다시 로그인 해주세요.');
//       }
//       return;
//     }
//
//     try {
//       final request = http.MultipartRequest('POST', uri)
//         ..files.add(await http.MultipartFile.fromPath(
//           'audio', // 서버에서 받을 파일의 필드명
//           filePath,
//         ))
//         ..fields['userId'] = userId; // 사용자 식별을 위한 ID 전송
//
//       final response = await request.send();
//
//       if (response.statusCode == 200) {
//         final responseBody = await response.stream.bytesToString();
//         final correctedResult = responseBody; // 서버 응답이 최종 텍스트라고 가정
//
//         setState(() {
//           correctedText = correctedResult;
//           statusText = '분석이 완료되었습니다.';
//         });
//       } else {
//         setState(() {
//           statusText = '분석 실패: 서버 오류 코드 ${response.statusCode}';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         statusText = '전송 중 에러 발생: $e';
//       });
//     }
//   }
//
//   // 텍스트 초기화
//   void _clearText() async {
//     if (await _audioRecorder.isRecording()) {
//       await _audioRecorder.stop();
//     }
//     setState(() {
//       correctedText = '';
//       statusText = '녹음하려면 탭하세요';
//       isRecording = false;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('음성 교정하기'),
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
//               '음성을 텍스트로 변환하고 교정합니다:',
//               style: const TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 20,
//               ),
//             ),
//             const SizedBox(height: 20),
//             Container(
//               width: double.infinity,
//               height: 200,
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade50,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: Colors.green.shade200),
//                 boxShadow: const [ /* ... */ ],
//               ),
//               child: SingleChildScrollView(
//                 child: Text(
//                   correctedText.isEmpty ? statusText : correctedText,
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: correctedText.isEmpty && !isRecording
//                         ? Colors.grey.shade500
//                         : Colors.black,
//                   ),
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 40),
//
//             Center(
//               child: Column(
//                 children: [
//                   AnimatedBuilder(
//                     animation: _pulseAnimation,
//                     builder: (context, child) {
//                       return Transform.scale(
//                         scale: isRecording ? _pulseAnimation.value : 1.0,
//                         child: GestureDetector(
//                           onTap: isRecording ? _stopRecordingAndUpload : _startRecording,
//                           child: Container(
//                             width: 100,
//                             height: 100,
//                             decoration: BoxDecoration(
//                               shape: BoxShape.circle,
//                               color: isRecording ? Colors.red.shade500 : Colors.green.shade500,
//                               boxShadow: const [ /* ... */ ],
//                             ),
//                             child: Icon(
//                               isRecording ? Icons.stop : Icons.mic,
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
//                     statusText,
//                     style: TextStyle(
//                       color: Colors.grey.shade600,
//                       fontSize: 14,
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//                   ElevatedButton(
//                     onPressed: _clearText,
//                     child: const Text('텍스트 지우기'),
//                     // ... style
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

import 'package:flutter/material.dart';
import 'package:my_app/services/auth_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'dart:io';      // [필수] 파일 처리를 위해 추가
import 'dart:convert'; // [필수] JSON 처리를 위해 추가

class TranslationPage extends StatefulWidget {
  const TranslationPage({super.key});

  @override
  State<TranslationPage> createState() => _TranslationPageState();
}

class _TranslationPageState extends State<TranslationPage> with TickerProviderStateMixin {
  // --- 상태 관리 변수 ---
  String correctedText = '';
  String statusText = '녹음하려면 탭하세요';
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  final AuthService authService = AuthService();
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool isRecording = false;

  // serverBaseUrl이 전역에 없다면 여기에 임시 선언하세요.
  // const String serverBaseUrl = 'http://192.168.0.x:3000';

  @override
  void initState() {
    super.initState();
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
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    if (await Permission.microphone.request() != PermissionStatus.granted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('녹음을 위해 마이크 권한이 필요합니다.')),
        );
      }
      return;
    }
    try {
      final dir = await getApplicationDocumentsDirectory();
      // 파일명 중복 방지를 위해 시간 추가
      final path = '${dir.path}/translation_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc), path: path);

      setState(() {
        isRecording = true;
        statusText = '듣고 있어요...';
        correctedText = '';
        _pulseController.repeat(reverse: true);
      });
    } catch (e) {
      if (mounted) setState(() => statusText = '녹음 시작 실패: $e');
    }
  }

  Future<void> _stopRecordingAndUpload() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        isRecording = false;
        statusText = '분석 준비 중...';
        _pulseController.stop();
        _pulseController.reset();
      });

      if (path != null) {
        await _uploadAudio(path);
      }
    } catch (e) {
      if (mounted) setState(() => statusText = '녹음 중지 실패: $e');
    }
  }

  // [수정됨] S3 Pre-signed URL 방식 적용
  Future<void> _uploadAudio(String filePath) async {
    final String? userId = await authService.getCurrentUserId();
    if (userId == null) {
      if (mounted) setState(() => statusText = '오류: 로그인 필요');
      return;
    }

    final filename = filePath.split('/').last;

    try {
      // ---------------------------------------------------------
      // 1단계: 업로드 URL 요청 (JSON 전송)
      // ---------------------------------------------------------
      setState(() => statusText = '1/3. 서버 연결 중...');

      final urlResponse = await http.post(
        Uri.parse('$serverBaseUrl/api/s3-upload-url'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'filename': filename,
          'userId': userId,
          'word': 'translation_request', // 번역 요청임을 표시
        }),
      );

      if (urlResponse.statusCode != 200) throw Exception('URL 발급 실패');

      final urlData = jsonDecode(urlResponse.body);
      final String uploadUrl = urlData['url'];
      final String s3Key = urlData['key'];

      // ---------------------------------------------------------
      // 2단계: S3 업로드 (Binary 전송)
      // ---------------------------------------------------------
      setState(() => statusText = '2/3. 음성 전송 중...');

      final file = File(filePath);
      final fileBytes = await file.readAsBytes();

      final s3Response = await http.put(
        Uri.parse(uploadUrl),
        headers: {'Content-Type': 'audio/m4a'},
        body: fileBytes,
      );

      if (s3Response.statusCode != 200) throw Exception('S3 업로드 실패');

      // ---------------------------------------------------------
      // 3단계: 분석(번역/교정) 요청 (JSON 전송)
      // ---------------------------------------------------------
      setState(() => statusText = '3/3. AI 분석 및 교정 중...');

      final analyzeResponse = await http.post(
        Uri.parse('$serverBaseUrl/analyze-pronunciation'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          's3Key': s3Key,
          'word': 'translation_request',
        }),
      );

      if (analyzeResponse.statusCode == 200) {
        final responseData = jsonDecode(analyzeResponse.body);
        setState(() {
          // 백엔드에서 주는 분석 결과 메시지를 화면에 표시
          // (백엔드 로직에 따라 result 필드명은 다를 수 있음)
          correctedText = responseData['result'] ?? responseData['message'] ?? '분석 완료';
          statusText = '완료되었습니다.';
        });
      } else {
        throw Exception('분석 요청 실패: ${analyzeResponse.statusCode}');
      }

    } catch (e) {
      setState(() {
        statusText = '오류 발생: $e';
      });
      print('에러 상세: $e');
    }
  }

  void _clearText() async {
    if (await _audioRecorder.isRecording()) {
      await _audioRecorder.stop();
    }
    setState(() {
      correctedText = '';
      statusText = '녹음하려면 탭하세요';
      isRecording = false;
      _pulseController.stop();
      _pulseController.reset();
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
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A4CAF50),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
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
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x4D4CAF50),
                                  blurRadius: 15,
                                  offset: Offset(0, 5),
                                ),
                              ],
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade200,
                      foregroundColor: Colors.black87,
                      elevation: 0,
                    ),
                    child: const Text('텍스트 지우기'),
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