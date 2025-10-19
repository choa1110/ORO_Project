// import 'package:flutter/material.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:speech_to_text/speech_to_text.dart';
//
// class PronunciationPracticePage extends StatefulWidget {
//   const PronunciationPracticePage({super.key});
//
//   @override
//   State<PronunciationPracticePage> createState() =>
//       _PronunciationPracticePageState();
// }
//
// class _PronunciationPracticePageState extends State<PronunciationPracticePage>
//     with TickerProviderStateMixin {
//   // --- UI 및 상태 관리 변수 ---
//   final List<String> practiceWords = [
//     '발음', '숫사슴', '챠프포프킨', '간장공장 공장장',
//     '경찰청 쇠창살', '라디오', '언어', '토마토'
//   ];
//   String selectedWord = '';
//   // 'feedback' 변수를 실시간 인식 결과를 보여주는 용도로 활용
//   String recognizedText = '';
//   late AnimationController _pulseController;
//   late Animation<double> _pulseAnimation;
//
//   // --- 실시간 음성 인식(STT) 변수 ---
//   final SpeechToText _speechToText = SpeechToText();
//   bool _speechEnabled = false;
//   bool isRecording = false; // 기존 isRecording 변수를 _speechToText.isListening 과 연동
//
//   @override
//   void initState() {
//     super.initState();
//     _pulseController = AnimationController(
//       duration: const Duration(milliseconds: 1000),
//       vsync: this,
//     );
//     _pulseAnimation = Tween<double>(
//       begin: 1.0,
//       end: 1.1,
//     ).animate(CurvedAnimation(
//       parent: _pulseController,
//       curve: Curves.easeInOut,
//     ));
//
//     // [변경] 실시간 음성 인식 초기화
//     _initSpeech();
//   }
//
//   @override
//   void dispose() {
//     _pulseController.dispose();
//     super.dispose();
//   }
//
//   // [변경] speech_to_text 초기화 및 권한 요청
//   void _initSpeech() async {
//     // 마이크 권한 요청
//     final status = await Permission.microphone.request();
//     if (status != PermissionStatus.granted) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//               content: Text('마이크 권한이 필요합니다. 앱 설정에서 권한을 허용해주세요.')),
//         );
//       }
//       openAppSettings();
//       return;
//     }
//     // STT 서비스 초기화
//     _speechEnabled = await _speechToText.initialize();
//     if (mounted) {
//       setState(() {});
//     }
//   }
//
//   // [기존 UI 로직] 단어 선택
//   void _selectWord(String word) {
//     setState(() {
//       selectedWord = word;
//       recognizedText = '';
//     });
//   }
//
//   // [변경] 실시간 녹음(듣기) 시작
//   void _startListening() async {
//     if (!_speechEnabled || selectedWord.isEmpty) return;
//     setState(() {
//       recognizedText = '';
//     });
//     _pulseController.repeat(reverse: true);
//
//     await _speechToText.listen(
//       onResult: (result) {
//         if (mounted) {
//           setState(() {
//             // 실시간으로 인식된 단어를 화면에 업데이트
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
//   // [변경] 녹음(듣기) 중지
//   void _stopListening() async {
//     _pulseController.stop();
//     _pulseController.reset();
//     await _speechToText.stop();
//     if (mounted) {
//       setState(() {});
//     }
//   }
//
//
//   // [기존 UI 로직] 연습 초기화
//   void _resetPractice() {
//     setState(() {
//       selectedWord = '';
//       recognizedText = '';
//       if (_speechToText.isListening) {
//         _speechToText.stop();
//       }
//       _pulseController.stop();
//       _pulseController.reset();
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // isRecording 상태를 _speechToText.isListening 에 맞게 동기화
//     isRecording = _speechToText.isListening;
//     final width = MediaQuery.of(context).size.width;
//     final height = MediaQuery.of(context).size.height;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('발음 연습하기'),
//         backgroundColor: Colors.blue.shade600,
//         foregroundColor: Colors.white,
//         elevation: 0,
//         actions: [
//           IconButton(
//             onPressed: _resetPractice,
//             icon: const Icon(Icons.refresh),
//           ),
//         ],
//       ),
//       body: Container(
//         width: width,
//         height: height,
//         padding: EdgeInsets.all(width * 0.06),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               '연습할 단어를 선택해주세요:',
//               style: Theme.of(context).textTheme.titleLarge?.copyWith(
//                 fontWeight: FontWeight.bold,
//                 fontSize: width * 0.05,
//               ),
//             ),
//             SizedBox(height: height * 0.02),
//             Expanded(
//               flex: 2,
//               child: GridView.builder(
//                 gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 2,
//                   crossAxisSpacing: 12,
//                   mainAxisSpacing: 12,
//                   childAspectRatio: 2.5,
//                 ),
//                 itemCount: practiceWords.length,
//                 itemBuilder: (context, index) {
//                   final word = practiceWords[index];
//                   final isSelected = selectedWord == word;
//                   return GestureDetector(
//                     onTap:
//                     isRecording ? null : () => _selectWord(word), // 녹음 중 단어 변경 방지
//                     child: Container(
//                       decoration: BoxDecoration(
//                         color: isSelected
//                             ? Colors.blue.shade100
//                             : Colors.grey.shade50,
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(
//                           color: isSelected
//                               ? Colors.blue.shade300
//                               : Colors.grey.shade300,
//                           width: isSelected ? 2 : 1,
//                         ),
//                         boxShadow: const [
//                           BoxShadow(
//                             color: Color(0x1A000000),
//                             blurRadius: 5,
//                             offset: Offset(0, 2),
//                           ),
//                         ],
//                       ),
//                       child: Center(
//                         child: Text(
//                           word,
//                           style: TextStyle(
//                             fontWeight: FontWeight.w600,
//                             color: isSelected
//                                 ? Colors.blue.shade700
//                                 : Colors.grey.shade700,
//                             fontSize: width * 0.035,
//                           ),
//                           textAlign: TextAlign.center,
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//             SizedBox(height: height * 0.03),
//             if (selectedWord.isNotEmpty) ...[
//               Center(
//                 child: Column(
//                   children: [
//                     Text(
//                       '단어 연습하기:',
//                       style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                         fontSize: width * 0.04,
//                       ),
//                     ),
//                     SizedBox(height: height * 0.01),
//                     Text(
//                       selectedWord,
//                       style:
//                       Theme.of(context).textTheme.headlineMedium?.copyWith(
//                         fontWeight: FontWeight.bold,
//                         color: Colors.blue.shade600,
//                         fontSize: width * 0.07,
//                       ),
//                     ),
//                     SizedBox(height: height * 0.03),
//                     AnimatedBuilder(
//                       animation: _pulseAnimation,
//                       builder: (context, child) {
//                         return Transform.scale(
//                           scale: isRecording ? _pulseAnimation.value : 1.0,
//                           // [변경] 버튼 하나로 듣기 시작/중지 제어
//                           child: GestureDetector(
//                             onTap:
//                             isRecording ? _stopListening : _startListening,
//                             child: Container(
//                               width: width * 0.25,
//                               height: width * 0.25,
//                               decoration: BoxDecoration(
//                                 shape: BoxShape.circle,
//                                 color: isRecording
//                                     ? Colors.red.shade500
//                                     : Colors.blue.shade500,
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: isRecording
//                                         ? const Color(0x4DFF0000)
//                                         : const Color(0x4D2196F3),
//                                     blurRadius: 15,
//                                     offset: const Offset(0, 5),
//                                   ),
//                                 ],
//                               ),
//                               // [변경] 녹음 중 아이콘 변경
//                               child: Icon(
//                                 isRecording ? Icons.stop : Icons.mic,
//                                 size: width * 0.1,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     SizedBox(height: height * 0.02),
//                     Text(
//                       isRecording ? '탭하여 녹음 중지' : '녹음하려면 탭하세요',
//                       style: TextStyle(
//                         color: Colors.grey.shade600,
//                         fontSize: width * 0.035,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//             const Spacer(),
//             // [변경] 실시간 인식 결과 표시
//             if (recognizedText.isNotEmpty)
//               Container(
//                 width: double.infinity,
//                 padding: EdgeInsets.all(width * 0.04),
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade100,
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: Colors.grey.shade200),
//                 ),
//                 child: Center(
//                   child: Text(
//                     recognizedText,
//                     style: Theme.of(context).textTheme.bodyLarge?.copyWith(
//                       fontSize: width * 0.045,
//                       fontWeight: FontWeight.w500,
//                       color: Colors.black87,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//               ),
//             SizedBox(height: height * 0.02),
//           ],
//         ),
//       ),
//     );
//   }
// }
//


import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart'; // speech_to_text 대신 record 사용
import 'package:http/http.dart' as http; // 서버 통신용
import 'package:path_provider/path_provider.dart'; // 파일 경로용

class PronunciationPracticePage extends StatefulWidget {
  const PronunciationPracticePage({super.key});

  @override
  State<PronunciationPracticePage> createState() =>
      _PronunciationPracticePageState();
}

class _PronunciationPracticePageState extends State<PronunciationPracticePage>
    with TickerProviderStateMixin {
  // --- UI 및 상태 관리 변수 ---
  final List<String> practiceWords = [
    '발음', '숫사슴', '챠프포프킨', '간장공장 공장장',
    '경찰청 쇠창살', '라디오', '언어', '토마토'
  ];
  String selectedWord = '';
  String statusText = ''; //실시간 결과 x , 상태 메시지 표시
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  final AudioRecorder _audioRecorder = AudioRecorder();
  bool isRecording = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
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

  // [기존 UI 로직] 단어 선택
  void _selectWord(String word) {
    setState(() {
      selectedWord = word;
      statusText = '';
    });
  }


  // 녹음 시작
  Future<void> _startRecording() async {
    if (selectedWord.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('먼저 연습할 단어를 선택해주세요.')),
      );
      return;
    }
    // 마이크 권한 확인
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
      final path = '${dir.path}/pronunciation_practice.m4a';

      // 녹음 시작 (m4a 포맷)
      await _audioRecorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);

      setState(() {
        isRecording = true;
        statusText = '녹음 중...';
        _pulseController.repeat(reverse: true);
      });
    } catch (e) {
      if (mounted) {
        setState(() => statusText = '녹음 시작 실패: $e');
      }
    }
  }

  // 녹음 중지 및 파일 업로드
  Future<void> _stopRecordingAndUpload() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        isRecording = false;
        statusText = '녹음 완료. 서버로 전송 중...';
        _pulseController.stop();
        _pulseController.reset();
      });

      if (path != null) {
        // 녹음된 파일을 서버로 업로드
        await _uploadAudio(path, selectedWord);
      }
    } catch (e) {
      if (mounted) {
        setState(() => statusText = '녹음 중지 실패: $e');
      }
    }
  }

  // 서버로 음성 파일 업로드하는 함수
  Future<void> _uploadAudio(String filePath, String word) async {
    // TODO: 'YOUR_SERVER_ENDPOINT'를 실제 서버의 API 엔드포인트로 변경하세요.
    final uri = Uri.parse('YOUR_SERVER_ENDPOINT/analyze-pronunciation');

    try {
      final request = http.MultipartRequest('POST', uri)
        ..files.add(await http.MultipartFile.fromPath(
          'audio', // 서버에서 받을 파일의 필드명
          filePath,
        ))
        ..fields['word'] = word; // 어떤 단어를 녹음했는지 정보 전송
      // TODO: 필요한 경우 사용자 ID 등 추가 정보 전송
      // ..fields['userId'] = 'user123';

      final response = await request.send();

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        setState(() {
          statusText = '분석 완료! 다음 단어를 연습하세요.';
          print('서버 응답: $responseBody');
        });
      } else {
        setState(() {
          statusText = '업로드 실패: 서버 오류 코드 ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        statusText = '전송 중 에러 발생: $e';
      });
    }
  }


  // 연습 초기화
  void _resetPractice() async {
    if (await _audioRecorder.isRecording()) {
      await _audioRecorder.stop();
    }
    setState(() {
      selectedWord = '';
      statusText = '';
      isRecording = false;
      _pulseController.stop();
      _pulseController.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        title: const Text('발음 패턴 수집'), // 페이지 목적에 맞게 제목 변경
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _resetPractice,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Container(
        width: width,
        height: height,
        padding: EdgeInsets.all(width * 0.06),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '튜닝을 위해 단어를 선택하고 발음해주세요:', // 안내 문구 변경
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: width * 0.05,
              ),
            ),
            SizedBox(height: height * 0.02),
            Expanded(
              flex: 2,
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.5,
                ),
                itemCount: practiceWords.length,
                itemBuilder: (context, index) {
                  final word = practiceWords[index];
                  final isSelected = selectedWord == word;
                  return GestureDetector(
                    onTap:
                    isRecording ? null : () => _selectWord(word), // 녹음 중 단어 변경 방지
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.blue.shade100
                            : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? Colors.blue.shade300
                              : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          word,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.blue.shade700
                                : Colors.grey.shade700,
                            fontSize: width * 0.035,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: height * 0.03),
            if (selectedWord.isNotEmpty) ...[
              Center(
                child: Column(
                  children: [
                    Text(
                      '아래 단어를 따라 읽어주세요:',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: width * 0.04,
                      ),
                    ),
                    SizedBox(height: height * 0.01),
                    Text(
                      selectedWord,
                      style:
                      Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade600,
                        fontSize: width * 0.07,
                      ),
                    ),
                    SizedBox(height: height * 0.03),
                    AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: isRecording ? _pulseAnimation.value : 1.0,
                          child: GestureDetector(
                            onTap: isRecording ? _stopRecordingAndUpload : _startRecording,
                            child: Container(
                              width: width * 0.25,
                              height: width * 0.25,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isRecording
                                    ? Colors.red.shade500
                                    : Colors.blue.shade500,
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x4D2196F3),
                                    blurRadius: 15,
                                    offset: Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Icon(
                                isRecording ? Icons.stop : Icons.mic,
                                size: width * 0.1,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: height * 0.02),
                    Text(
                      isRecording ? '탭하여 녹음 중지' : '탭하여 녹음 시작',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: width * 0.035,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const Spacer(),
            // 실시간 결과 대신 현재 상태를 보여주는 위젯
            if (statusText.isNotEmpty)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(width * 0.04),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Center(
                  child: Text(
                    statusText,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: width * 0.045,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            SizedBox(height: height * 0.02),
          ],
        ),
      ),
    );
  }
}
