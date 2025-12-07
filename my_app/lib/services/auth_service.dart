// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:flutter/foundation.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
//
// class AuthService {
//   // final String baseUrl = kIsWeb
//   //     ? "http://172.30.1.42:3000"   // 웹 브라우저 실행 시 PC IP
//   //     : "http://10.0.2.2:3000";     // 안드로이드 에뮬레이터 실행 시
// //192.168.0.6
//   final String baseUrl = "http://172.30.1.92:3000";
//   final storage = const FlutterSecureStorage();
//
//   Future<String?> register(String email, String password) async {
//     try{
//       final response = await http.post(
//         Uri.parse('$baseUrl/register'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({'email': email, 'password': password}),
//       );
//       if(response.statusCode == 200){
//         return null;
//       } else{
//         final errorData = jsonDecode(response.body);
//         return errorData['message'] ?? '알 수 없는 오류가 발생했습니다.';
//       }
//     } catch (e){
//       print("회원가입 중 에러: $e");
//       return '서버와 통신할 수 없습니다.';
//     }
//   }
//
//   Future<bool> login(String email, String password) async {
//     try{
//       final response = await http.post(
//         Uri.parse('$baseUrl/login'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({'email': email, 'password': password}),
//       );
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         final token =  data['token'];
//
//         await storage.write(key: 'auth_token', value: token);
//
//         return true;
//       } else {
//         return false;
//       }
//     } catch(e){
//       print("로그인 중 에러: $e");
//       return false;
//     }
//   }
//
//   //저장된 토큰 가져오기(자동 로그인)
//   Future<String?> getToken() async {
//     return await storage.read(key: 'auth_token');
//   }
//
//   //로그아웃
//   Future<void> logout() async{
//     await storage.delete(key: 'auth_token');
//   }
//
//   //로그인 상태 확인
//   Future<bool> isLoggedIn() async{
//     final token = await getToken();
//     return token != null;
//   }
// }

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

// const String serverBaseUrl = "http://192.168.0.10:3000";
const String serverBaseUrl = "http://192.168.0.26:3000";
class AuthService {
  final storage = const FlutterSecureStorage();

  Future<String?> getCurrentUserId() async {
    final token = await storage.read(key: 'auth_token');

    if (token == null || JwtDecoder.isExpired(token)) {
      await logout();
      return null;
    }

    try {
      Map<String, dynamic> decodedToken = JwtDecoder.decode(token);

      final userId = decodedToken['id']?.toString();

      return userId;
    } catch (e) {
      print('토큰 디코딩 에러: $e');
      return null;
    }
  }

  Future<String?> register(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$serverBaseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      if (response.statusCode == 200) {
        return null;
      } else {
        final errorData = jsonDecode(response.body);
        return errorData['message'] ?? '알 수 없는 오류가 발생했습니다.';
      }
    } catch (e) {
      print("회원가입 중 에러: $e");
      return '서버와 통신할 수 없습니다.';
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$serverBaseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token'];
        await storage.write(key: 'auth_token', value: token);
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print("로그인 중 에러: $e");
      return false;
    }
  }

  Future<String?> getToken() async {
    return await storage.read(key: 'auth_token');
  }

  Future<void> logout() async {
    await storage.delete(key: 'auth_token');
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    if (token == null || JwtDecoder.isExpired(token)) {
      return false;
    }
    return true;
  }
}