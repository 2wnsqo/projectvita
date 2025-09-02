import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart'; // SVG 이미지를 사용하기 위해 추가된 패키지
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import './screen_sign.dart';
import './screen_index.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  var formKey = GlobalKey<FormState>();
  var idController = TextEditingController();
  var passwordController = TextEditingController();
  bool _isPasswordVisible = false; // 비밀번호 가시성 토글

  // 로그인 함수
  loginUser() async {
    try {
      var response = await http.post(
        Uri.parse('http://10.10.10.150:5000/login'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          'username': idController.text.trim(),
          'password': passwordController.text.trim(),
        }),
      );

      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        if (responseBody['success'] == true) {
          String token = responseBody['access_token'];
          int userId = responseBody['user']['id'];
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString('jwt_token', token);
          await prefs.setInt('user_id', userId);

          Fluttertoast.showToast(msg: "로그인을 성공하였습니다.");
          Get.off(() => IndexScreen(userId: userId.toString()));
        } else {
          Fluttertoast.showToast(msg: responseBody['message']);
        }
      } else {
        Fluttertoast.showToast(msg: "로그인에 실패하였습니다");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "로그인에 실패하였습니다: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // 배경색을 흰색으로 설정
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // SVG 이미지를 사용하는 부분을 테두리와 함께 감쌈
                  Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.green, // 원 내부 색상 초록색으로 설정
                    ),
                    padding: EdgeInsets.all(20), // 아이콘과 원 사이 간격을 위해 패딩 추가
                    child: SvgPicture.asset(
                      'images/logo.svg',
                      color: Colors.white, // 아이콘 색상을 흰색으로 변경
                    ),
                  ),
                  SizedBox(height: 30),
                  Text(
                    'VitaView',
                    style: TextStyle(
                      fontSize: 60.0,
                      color: Colors.green, // 텍스트 색상 초록색으로 변경
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 30),
                  Form(
                    key: formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: idController,
                          decoration: InputDecoration(
                            labelText: '아이디',
                            labelStyle:
                                TextStyle(color: Colors.green), // 라벨 색상 초록색
                            hintText: '아이디를 입력해주세요',
                            hintStyle:
                                TextStyle(color: Colors.black38), // 힌트 색상 회색
                            filled: true,
                            fillColor: Colors.grey[200], // 입력 필드 배경 회색으로 변경
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.green),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.green),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:
                                  BorderSide(color: Colors.green, width: 2),
                            ),
                          ),
                          style: TextStyle(color: Colors.black), // 입력 텍스트 색상 검정
                          validator: (val) => val == "" ? "아이디를 입력해주세요" : null,
                        ),
                        SizedBox(height: 15),
                        TextFormField(
                          controller: passwordController,
                          obscureText: !_isPasswordVisible,
                          decoration: InputDecoration(
                            labelText: '비밀번호',
                            labelStyle: TextStyle(color: Colors.green),
                            hintText: '비밀번호를 입력해주세요',
                            hintStyle: TextStyle(color: Colors.black38),
                            filled: true,
                            fillColor: Colors.grey[200],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.green),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.green),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:
                                  BorderSide(color: Colors.green, width: 2),
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isPasswordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.green,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isPasswordVisible = !_isPasswordVisible;
                                });
                              },
                            ),
                          ),
                          style: TextStyle(color: Colors.black),
                          validator: (val) => val == "" ? "비밀번호를 입력해주세요" : null,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        loginUser();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green, // 버튼 배경색을 초록색으로 설정
                      padding:
                          EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      '로그인',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '멤버가 아니십니까?',
                        style: TextStyle(color: Colors.black87),
                      ),
                      GestureDetector(
                        onTap: () => Get.to(() => SignupPage()),
                        child: Text(
                          ' 회원가입하기',
                          style: TextStyle(
                            color: Colors.green,
                            decoration: TextDecoration.underline,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
