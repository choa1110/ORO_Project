// import 'package:flutter/material.dart';
// import 'package:my_app/services/auth_service.dart'; // [추가] AuthService 임포트
// import 'package:permission_handler/permission_handler.dart';
// import 'package:record/record.dart'; // speech_to_text 대신 record 사용
// import 'package:http/http.dart' as http; // 서버 통신용
// import 'package:path_provider/path_provider.dart'; // 파일 경로용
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
//   // UI 및 상태 관리 변수
//   final List<String> practiceWords = [
//     '발음', '숫사슴', '챠프포프킨', '간장공장 공장장',
//     '경찰청 쇠창살', '라디오', '언어', '토마토'
//   ];
//   String selectedWord = '';
//   String statusText = '';
//   late AnimationController _pulseController;
//   late Animation<double> _pulseAnimation;
//
//   final AudioRecorder _audioRecorder = AudioRecorder();
//   final AuthService authService = AuthService();
//   bool isRecording = false;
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
//   }
//
//   @override
//   void dispose() {
//     _pulseController.dispose();
//     _audioRecorder.dispose();
//     super.dispose();
//   }
//
//   void _selectWord(String word) {
//     setState(() {
//       selectedWord = word;
//       statusText = '';
//     });
//   }
//
//   Future<void> _startRecording() async {
//     if (selectedWord.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('먼저 연습할 단어를 선택해주세요.')),
//       );
//       return;
//     }
//     if (await Permission.microphone.request() != PermissionStatus.granted) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('녹음을 위해 마이크 권한이 필요합니다.')),
//         );
//       }
//       return;
//     }
//     try {
//       final dir = await getApplicationDocumentsDirectory();
//       final path = '${dir.path}/pronunciation_practice.m4a';
//
//       print('>>> [녹음 시작] 이 경로에 파일을 생성합니다: $path');
//
//       await _audioRecorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
//       setState(() {
//         isRecording = true;
//         statusText = '녹음 중...';
//         _pulseController.repeat(reverse: true);
//       });
//     } catch (e) {
//       print('!!! [녹음 시작 실패] 오류 발생: $e');
//       if (mounted) {
//         setState(() => statusText = '녹음 시작 실패: $e');
//       }
//     }
//   }
//
//   Future<void> _stopRecordingAndUpload() async {
//     try {
//       final path = await _audioRecorder.stop();
//
//       print('>>> [녹음 중지] 성공! 파일이 임시 저장되었습니다.');
//       print('>>> [파일 경로] $path');
//
//       setState(() {
//         isRecording = false;
//         statusText = '녹음 완료. 서버로 전송 중...';
//         _pulseController.stop();
//         _pulseController.reset();
//       });
//       if (path != null) {
//         await _uploadAudio(path, selectedWord);
//       } else {
//         print('!!! [파일 생성 실패] 녹음은 중지되었으나 파일 경로가 null입니다.');
//       }
//     } catch (e) {
//       print('!!! [녹음 중지 실패] 오류 발생: $e');
//       if (mounted) {
//         setState(() => statusText = '녹음 중지 실패: $e');
//       }
//     }
//   }
//
//   // 서버로 음성 파일과 실제 사용자 ID를 업로드
//   Future<void> _uploadAudio(String filePath, String word) async {
//
//     final uri = Uri.parse('$serverBaseUrl/analyze-pronunciation');
//
//     // AuthService를 통해 현재 로그인된 사용자의 ID를 가져옵니다.
//     final String? userId = await authService.getCurrentUserId();
//
//     // userId가 null이면 (로그아웃 상태 등) 함수를 중단합니다.
//     if (userId == null) {
//       print('!!! [업로드 실패] 사용자 ID가 null입니다. (로그인 필요)');
//       if (mounted) {
//         setState(() => statusText = '오류: 사용자 정보를 찾을 수 없습니다. 다시 로그인 해주세요.');
//       }
//       return;
//     }
//     print('>>> [업로드 시도] 서버로 파일 전송을 시작합니다.');
//     print('   > 엔드포인트: $uri');
//     print('   > 로컬 파일: $filePath');
//     print('   > 전송 단어: $word');
//     print('   > 사용자 ID: $userId');
//
//     try {
//       final request = http.MultipartRequest('POST', uri)
//         ..files.add(await http.MultipartFile.fromPath(
//           'audio',
//           filePath,
//         ))
//         ..fields['word'] = word // 어떤 단어를 녹음했는지 정보 전송
//         ..fields['userId'] = userId; // 사용자 식별을 위한 ID 전송
//
//       final response = await request.send();
//
//       print('>>> [업로드 응답] 서버 상태 코드: ${response.statusCode}');
//
//       if (response.statusCode == 200) {
//         final responseBody = await response.stream.bytesToString();
//         setState(() {
//           statusText = '분석 완료! 다음 단어를 연습하세요.';
//           print('서버 응답: $responseBody');
//         });
//       } else {
//         setState(() {
//           statusText = '업로드 실패: 서버 오류 코드 ${response.statusCode}';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         statusText = '전송 중 에러 발생: $e';
//       });
//     }
//   }
//
//   void _resetPractice() async {
//     if (await _audioRecorder.isRecording()) {
//       await _audioRecorder.stop();
//     }
//     setState(() {
//       selectedWord = '';
//       statusText = '';
//       isRecording = false;
//       _pulseController.stop();
//       _pulseController.reset();
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final width = MediaQuery.of(context).size.width;
//     final height = MediaQuery.of(context).size.height;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('발음 패턴 수집'),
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
//               '튜닝을 위해 단어를 선택하고 발음해주세요:',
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
//                       '아래 단어를 따라 읽어주세요:',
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
//                           child: GestureDetector(
//                             onTap: isRecording ? _stopRecordingAndUpload : _startRecording,
//                             child: Container(
//                               width: width * 0.25,
//                               height: width * 0.25,
//                               decoration: BoxDecoration(
//                                 shape: BoxShape.circle,
//                                 color: isRecording
//                                     ? Colors.red.shade500
//                                     : Colors.blue.shade500,
//                                 boxShadow: const [
//                                   BoxShadow(
//                                     color: Color(0x4D2196F3),
//                                     blurRadius: 15,
//                                     offset: Offset(0, 5),
//                                   ),
//                                 ],
//                               ),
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
//                       isRecording ? '탭하여 녹음 중지' : '탭하여 녹음 시작',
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
//             if (statusText.isNotEmpty)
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
//                     statusText,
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

import 'package:flutter/material.dart';
import 'package:my_app/services/auth_service.dart'; // [추가] AuthService 임포트
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart'; // speech_to_text 대신 record 사용
import 'package:http/http.dart' as http; // 서버 통신용
import 'package:path_provider/path_provider.dart'; // 파일 경로용
import 'dart:io'; // File 객체 사용을 위해 추가
import 'dart:convert'; // jsonEncode, jsonDecode 사용을 위해 추가

class PronunciationPracticePage extends StatefulWidget {
  const PronunciationPracticePage({super.key});

  @override
  State<PronunciationPracticePage> createState() =>
      _PronunciationPracticePageState();
}

class _PronunciationPracticePageState extends State<PronunciationPracticePage>
    with TickerProviderStateMixin {
  // UI 및 상태 관리 변수
  final List<String> practiceWords = [
    '발음', '숫사슴', '챠프포프킨', '간장공장 공장장',
    '경찰청 쇠창살', '라디오', '언어', '토마토'
  ];
  String selectedWord = '';
  String statusText = '';
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  final AudioRecorder _audioRecorder = AudioRecorder();
  final AuthService authService = AuthService();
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

  void _selectWord(String word) {
    setState(() {
      selectedWord = word;
      statusText = '';
    });
  }

  Future<void> _startRecording() async {
    if (selectedWord.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('먼저 연습할 단어를 선택해주세요.')),
      );
      return;
    }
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

      print('>>> [녹음 시작] 이 경로에 파일을 생성합니다: $path');

      await _audioRecorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
      setState(() {
        isRecording = true;
        statusText = '녹음 중...';
        _pulseController.repeat(reverse: true);
      });
    } catch (e) {
      print('!!! [녹음 시작 실패] 오류 발생: $e');
      if (mounted) {
        setState(() => statusText = '녹음 시작 실패: $e');
      }
    }
  }

  Future<void> _stopRecordingAndUpload() async {
    try {
      final path = await _audioRecorder.stop();

      print('>>> [녹음 중지] 성공! 파일이 임시 저장되었습니다.');
      print('>>> [파일 경로] $path');

      setState(() {
        isRecording = false;
        statusText = '녹음 완료. 서버로 전송 중...';
        _pulseController.stop();
        _pulseController.reset();
      });
      if (path != null) {
        await _uploadAudio(path, selectedWord);
      } else {
        print('!!! [파일 생성 실패] 녹음은 중지되었으나 파일 경로가 null입니다.');
      }
    } catch (e) {
      print('!!! [녹음 중지 실패] 오류 발생: $e');
      if (mounted) {
        setState(() => statusText = '녹음 중지 실패: $e');
      }
    }
  }

  // 서버로 음성 파일과 실제 사용자 ID를 업로드
  Future<void> _uploadAudio(String filePath, String word) async {

    final uri = Uri.parse('$serverBaseUrl/analyze-pronunciation');

    // AuthService를 통해 현재 로그인된 사용자의 ID를 가져옵니다.
    final String? userId = await authService.getCurrentUserId();

    // userId가 null이면 (로그아웃 상태 등) 함수를 중단합니다.
    if (userId == null) {
      print('!!! [업로드 실패] 사용자 ID가 null입니다. (로그인 필요)');
      if (mounted) {
        setState(() => statusText = '오류: 사용자 정보를 찾을 수 없습니다. 다시 로그인 해주세요.');
      }
      return;
    }

    // -------------------------------------------------------
    try {
      setState(() => statusText = '1/3. 업로드 주소 요청 중...');

      // -------------------------------------------------------
      // 1단계 서버에 Pre-Signed URL 요청
      // 서버에 구현해야 할 엔드포인트 예시: /api/s3-upload-url
      final urlResponse = await http.post(
        Uri.parse('$serverBaseUrl/api/s3-upload-url'), // 서버 엔드포인트 주소 확인 필요
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'filename': 'practice_${DateTime.now().millisecondsSinceEpoch}.m4a', // 유니크한 파일명 생성
          'userId': userId,
          'word': word,
        }),
      );

      if (urlResponse.statusCode != 200) {
        throw Exception('URL 발급 실패: ${urlResponse.body}');
      }

      final urlData = jsonDecode(urlResponse.body);
      final String presignedUrl = urlData['url']; // 서버가 준 S3 업로드 URL
      final String s3Key = urlData['key'];        // 서버가 저장할 파일의 Key(경로)

      // -------------------------------------------------------
      // 2단계 발급받은 URL로 S3에 파일 직접 업로드 (PUT)
      setState(() => statusText = '2/3. S3로 파일 전송 중...');

      final file = File(filePath);
      final fileBytes = await file.readAsBytes();

      final s3Response = await http.put(
        Uri.parse(presignedUrl),
        headers: {
          'Content-Type': 'audio/m4a', // S3 저장 시 타입 지정 중요
        },
        body: fileBytes,
      );

      if (s3Response.statusCode != 200) {
        throw Exception('S3 업로드 실패 (코드: ${s3Response.statusCode})');
      }

      // -------------------------------------------------------
      // 3단계 서버에 "업로드 완료" 알림 (STT 분석 요청)
      setState(() => statusText = '3/3. 분석 요청 중...');

      final completeResponse = await http.post(
        Uri.parse('$serverBaseUrl/analyze-pronunciation'), // 기존 분석 엔드포인트 재활용 가능
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          's3Key': s3Key, // 파일 자체 대신 S3 경로를 보냄
          'word': word,
        }),
      );

      if (completeResponse.statusCode == 200) {
        setState(() => statusText = '분석 완료! 결과: ${completeResponse.body}');
      } else {
        throw Exception('분석 요청 실패: ${completeResponse.statusCode}');
      }

    } catch (e) {
      print('!!! 에러 발생: $e');
      if (mounted) {
        setState(() => statusText = '에러: $e');
      }
    }

    // -------------------------------------------------------

    print('>>> [업로드 시도] 서버로 파일 전송을 시작합니다.');
    print('   > 엔드포인트: $uri');
    print('   > 로컬 파일: $filePath');
    print('   > 전송 단어: $word');
    print('   > 사용자 ID: $userId');



    // try {
    //   final request = http.MultipartRequest('POST', uri)
    //     ..files.add(await http.MultipartFile.fromPath(
    //       'audio',
    //       filePath,
    //     ))
    //     ..fields['word'] = word // 어떤 단어를 녹음했는지 정보 전송
    //     ..fields['userId'] = userId; // 사용자 식별을 위한 ID 전송
    //
    //   final response = await request.send();
    //
    //   print('>>> [업로드 응답] 서버 상태 코드: ${response.statusCode}');
    //
    //   if (response.statusCode == 200) {
    //     final responseBody = await response.stream.bytesToString();
    //     setState(() {
    //       statusText = '분석 완료! 다음 단어를 연습하세요.';
    //       print('서버 응답: $responseBody');
    //     });
    //   } else {
    //     setState(() {
    //       statusText = '업로드 실패: 서버 오류 코드 ${response.statusCode}';
    //     });
    //   }
    // } catch (e) {
    //   setState(() {
    //     statusText = '전송 중 에러 발생: $e';
    //   });
    // }
  }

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
        title: const Text('발음 패턴 수집'),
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
              '튜닝을 위해 단어를 선택하고 발음해주세요:',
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