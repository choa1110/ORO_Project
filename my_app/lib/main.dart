// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'translation_page.dart';
// import 'pronunciation_practice_page.dart';
// import 'history_page.dart';
// import 'settings_page.dart';
// import 'screens/start.dart';
//
// void main() {
//   runApp(const PronounceRightApp());
// }
//
// class PronounceRightApp extends StatelessWidget {
//   const PronounceRightApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'ORO Project',
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//         fontFamily: 'Roboto',
//         useMaterial3: true,
//       ),
//       home: const StartPage(), // 앱 시작 화면을 StartPage로 설정
//       debugShowCheckedModeBanner: false,
//     );
//   }
// }
//
// class MainPage extends StatefulWidget {
//   const MainPage({super.key});
//
//   @override
//   State<MainPage> createState() => _MainPageState();
// }
//
// class _MainPageState extends State<MainPage> with TickerProviderStateMixin {
//   bool showMenuButtons = false;
//   late AnimationController _slideController;
//   late Animation<Offset> _slideAnimation;
//
//   @override
//   void initState() {
//     super.initState();
//     _slideController = AnimationController(
//       duration: const Duration(milliseconds: 300),
//       vsync: this,
//     );
//     _slideAnimation = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
//         .animate(
//           CurvedAnimation(parent: _slideController, curve: Curves.easeInOut),
//         );
//   }
//
//   @override
//   void dispose() {
//     _slideController.dispose();
//     super.dispose();
//   }
//
//   void _handleStartPressed() {
//     HapticFeedback.lightImpact();
//     setState(() {
//       showMenuButtons = true;
//     });
//     _slideController.forward();
//   }
//
//   void _handleBackPressed() {
//     _slideController.reverse().then((_) {
//       setState(() {
//         showMenuButtons = false;
//       });
//     });
//   }
//
//   void _navigateToPage(String pageName) {
//     HapticFeedback.lightImpact();
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => _getPageWidget(pageName)),
//     );
//   }
//
//   Widget _getPageWidget(String pageName) {
//     switch (pageName) {
//       case '번역하기':
//         return const TranslationPage();
//       case '발음 연습하기':
//         return const PronunciationPracticePage();
//       case '기록보기':
//         return const HistoryPage();
//       case '설정':
//         return const SettingsPage();
//       default:
//         return const MainPage();
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         width: MediaQuery.of(context).size.width,
//         height: MediaQuery.of(context).size.height,
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [Colors.blue.shade50, Colors.white],
//           ),
//         ),
//         child: SafeArea(
//           child: Padding(
//             padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.06),
//             child: Column(
//               children: [
//                 // Header
//                 SizedBox(height: MediaQuery.of(context).size.height * 0.05),
//                 Text(
//                   'ORO 번역기',
//                   style: Theme.of(context).textTheme.displaySmall?.copyWith(
//                     fontWeight: FontWeight.bold,
//                     color: Colors.grey.shade800,
//                     fontSize: 32,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   '더 나은 소통을 위한 번역기',
//                   style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                     color: Colors.grey.shade600,
//                     fontSize: 16,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//
//                 const SizedBox(height: 60),
//
//                 // Company Logo (Recording Button)
//                 if (!showMenuButtons)
//                   Container(
//                     width: 140,
//                     height: 140,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       gradient: LinearGradient(
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                         colors: [Colors.blue.shade400, Colors.blue.shade600],
//                       ),
//                       boxShadow: [
//                         BoxShadow(
//                           color: const Color(0x4D2196F3),
//                           blurRadius: 20,
//                           offset: const Offset(0, 8),
//                         ),
//                       ],
//                     ),
//                     child: const Icon(Icons.mic, size: 60, color: Colors.white),
//                   ),
//
//                 const SizedBox(height: 80),
//
//                 // Main Buttons or Menu Buttons
//                 Expanded(
//                   child: showMenuButtons
//                       ? _buildMenuButtons()
//                       : _buildMainButtons(),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildMainButtons() {
//     return Column(
//       children: [
//         SizedBox(
//           width: double.infinity,
//           height: 60,
//           child: ElevatedButton(
//             onPressed: _handleStartPressed,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.blue.shade600,
//               foregroundColor: Colors.white,
//               elevation: 4,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(16),
//               ),
//             ),
//             child: Text(
//               '시작하기',
//               style: const TextStyle(
//                 fontWeight: FontWeight.bold,
//                 color: Colors.white,
//                 fontSize: 20,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildMenuButtons() {
//     final menuItems = [
//       {'name': '번역하기', 'icon': Icons.translate, 'color': Colors.green},
//       {
//         'name': '발음 연습하기',
//         'icon': Icons.record_voice_over,
//         'color': Colors.blue,
//       },
//       {'name': '기록보기', 'icon': Icons.history, 'color': Colors.purple},
//       {'name': '설정', 'icon': Icons.settings, 'color': Colors.grey},
//     ];
//
//     return Column(
//       children: [
//         Align(
//           alignment: Alignment.centerLeft,
//           child: IconButton(
//             onPressed: _handleBackPressed,
//             icon: const Icon(Icons.arrow_back),
//             iconSize: 28,
//           ),
//         ),
//
//         const SizedBox(height: 20),
//
//         Expanded(
//           child: SlideTransition(
//             position: _slideAnimation,
//             child: SingleChildScrollView(
//               // <--- 여기를 추가했습니다.
//               physics: const BouncingScrollPhysics(),
//               child: Column(
//                 children: menuItems
//                     .map(
//                       (item) => Padding(
//                         padding: const EdgeInsets.only(bottom: 16),
//                         child: SizedBox(
//                           width: double.infinity,
//                           height: 70,
//                           child: ElevatedButton(
//                             onPressed: () =>
//                                 _navigateToPage(item['name'] as String),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor:
//                                   (item['color'] as MaterialColor).shade50,
//                               foregroundColor:
//                                   (item['color'] as MaterialColor).shade700,
//                               elevation: 2,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(16),
//                                 side: BorderSide(
//                                   color:
//                                       (item['color'] as MaterialColor).shade200,
//                                   width: 1,
//                                 ),
//                               ),
//                             ),
//                             child: Row(
//                               children: [
//                                 Icon(
//                                   item['icon'] as IconData,
//                                   size: 28,
//                                   color:
//                                       (item['color'] as MaterialColor).shade600,
//                                 ),
//                                 const SizedBox(width: 16),
//                                 Text(
//                                   item['name'] as String,
//                                   style: TextStyle(
//                                     fontWeight: FontWeight.w600,
//                                     color: (item['color'] as MaterialColor)
//                                         .shade700,
//                                     fontSize: 16,
//                                   ),
//                                 ),
//                                 const Spacer(),
//                                 Icon(
//                                   Icons.arrow_forward_ios,
//                                   size: 16,
//                                   color:
//                                       (item['color'] as MaterialColor).shade400,
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                     )
//                     .toList(),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'translation_page.dart';
import 'pronunciation_practice_page.dart';
import 'history_page.dart';
import 'settings_page.dart';
import 'screens/start.dart';

void main() {
  runApp(const PronounceRightApp());
}

class PronounceRightApp extends StatelessWidget {
  const PronounceRightApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ORO Project',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: const StartPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}
class _MainPageState extends State<MainPage> with TickerProviderStateMixin {
  bool showMenuButtons = false;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
        .animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  void _handleStartPressed() {
    HapticFeedback.lightImpact();
    setState(() {
      showMenuButtons = true;
    });
    _slideController.forward();
  }

  void _handleBackPressed() {
    _slideController.reverse().then((_) {
      setState(() {
        showMenuButtons = false;
      });
    });
  }

  void _navigateToPage(String pageName) {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => _getPageWidget(pageName)),
    );
  }

  Widget _getPageWidget(String pageName) {
    switch (pageName) {
      case '번역하기':
        return const TranslationPage();
      case '발음 연습하기':
        return const PronunciationPracticePage();
      case '기록보기':
        return const HistoryPage();
      case '설정':
        return const SettingsPage();
      default:
        return const MainPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade50, Colors.white],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.06),
            child: Column(
              children: [
                // Header
                SizedBox(height: MediaQuery.of(context).size.height * 0.05),
                Text(
                  'ORO 번역기',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                    fontSize: 32,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '더 나은 소통을 위한 번역기',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey.shade600,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),

                // [수정 1] 메뉴가 열리면 상단 여백을 60 -> 20으로 줄임
                SizedBox(height: showMenuButtons ? 20 : 60),

                // Company Logo (Recording Button)
                if (!showMenuButtons)
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.blue.shade400, Colors.blue.shade600],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0x4D2196F3),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.mic, size: 60, color: Colors.white),
                  ),

                // [수정 2] 메뉴가 열리면 로고 자리(80)를 10으로 확 줄임 (공간 확보 핵심)
                SizedBox(height: showMenuButtons ? 10 : 80),

                // Main Buttons or Menu Buttons
                Expanded(
                  child: showMenuButtons
                      ? _buildMenuButtons()
                      : _buildMainButtons(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 60,
          child: ElevatedButton(
            onPressed: _handleStartPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade600,
              foregroundColor: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              '시작하기',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuButtons() {
    final menuItems = [
      {'name': '번역하기', 'icon': Icons.translate, 'color': Colors.green},
      {
        'name': '발음 연습하기',
        'icon': Icons.record_voice_over,
        'color': Colors.blue,
      },
      {'name': '기록보기', 'icon': Icons.history, 'color': Colors.purple},
      {'name': '설정', 'icon': Icons.settings, 'color': Colors.grey},
    ];

    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            onPressed: _handleBackPressed,
            icon: const Icon(Icons.arrow_back),
            iconSize: 28,
          ),
        ),

        const SizedBox(height: 10),

        Expanded(
          child: SlideTransition(
            position: _slideAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: menuItems.map((item) {
                return Padding(
                  // [수정 3] 버튼 간격을 줄임 (vertical 8 -> 4)
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: SizedBox(
                    width: double.infinity,
                    // [수정 4] 버튼 높이를 줄임 (70 -> 60)
                    height: 60,
                    child: ElevatedButton(
                      onPressed: () => _navigateToPage(item['name'] as String),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: (item['color'] as MaterialColor).shade50,
                        foregroundColor: (item['color'] as MaterialColor).shade700,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: (item['color'] as MaterialColor).shade200,
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            item['icon'] as IconData,
                            size: 26, // 아이콘 크기 약간 조절
                            color: (item['color'] as MaterialColor).shade600,
                          ),
                          const SizedBox(width: 16),
                          Text(
                            item['name'] as String,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: (item['color'] as MaterialColor).shade700,
                              fontSize: 16,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: (item['color'] as MaterialColor).shade400,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        // [수정 5] 하단 여백 제거 (필요시 복구)
        const SizedBox(height: 0),
      ],
    );
  }
}