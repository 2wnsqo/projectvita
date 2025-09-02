import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_svg/flutter_svg.dart'; // SVG 이미지를 사용하기 위해 추가된 패키지

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() {
    return _SplashScreenState();
  }
}

class _SplashScreenState extends State<SplashScreen> {
  Future<bool> checkLogin() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool isLogin = prefs.getBool('isLogin') ?? false;
    return isLogin;
  }

  void moveScreen() async {
    bool isLogin = await checkLogin();
    Get.offNamed(isLogin ? '/index' : '/login');
  }

  @override
  void initState() {
    super.initState();
    Timer(Duration(milliseconds: 2000), () {
      moveScreen();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            color: Colors.green, // 배경색을 초록색으로 설정
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'VitaView',
                  style: TextStyle(
                    fontSize: 60.0, // 텍스트 크기를 더 크게 설정
                    color: Colors.white, // 텍스트 색상 흰색으로 설정
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 40), // 더 큰 간격을 추가
                SvgPicture.asset(
                  'images/logo.svg', // logo.svg 아이콘으로 변경
                  width: 300, // 아이콘 크기를 더 크게 조정
                  height: 300, // 아이콘 크기를 더 크게 조정
                  color: Colors.white, // 아이콘 색상 흰색으로 설정
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
