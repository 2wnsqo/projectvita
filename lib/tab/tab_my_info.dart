import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyInfoPage extends StatefulWidget {
  @override
  _MyInfoPageState createState() => _MyInfoPageState();
}

class _MyInfoPageState extends State<MyInfoPage> {
  String? userName;
  String? name;
  String? birthday;
  String? gender;
  String? token;

  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _getToken();
  }

  Future<void> _getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token = prefs.getString('jwt_token');
    if (token != null) {
      await _fetchUserInfo();
    }
  }

  Future<void> _fetchUserInfo() async {
    if (token == null) return;

    try {
      final response = await http.get(
        Uri.parse('http://10.10.10.150:5000/user'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        print("서버 응답 데이터: $data");

        setState(() {
          userName = data['username'];
          name = data['name'];
          birthday = data['birthday'];
          gender = data['gender'];
        });
      } else {
        Fluttertoast.showToast(
          msg: '사용자 정보를 가져오는 데 실패했습니다. (상태 코드: ${response.statusCode})',
        );
      }
    } catch (e) {
      Fluttertoast.showToast(msg: '오류가 발생했습니다: $e');
    }
  }

  Future<void> _updateUserInfo() async {
    var newPassword = passwordController.text.trim();
    var confirmPassword = confirmPasswordController.text.trim();

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      Fluttertoast.showToast(msg: '모든 필드를 입력하세요.');
      return;
    }

    if (newPassword != confirmPassword) {
      Fluttertoast.showToast(msg: '비밀번호가 일치하지 않습니다.');
      return;
    }

    var response = await http.put(
      Uri.parse('http://10.10.10.150:5000/update_user'),
      headers: {
        "Content-Type": "application/json",
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'username': userName,
        'password': newPassword,
      }),
    );

    if (response.statusCode == 200) {
      Fluttertoast.showToast(msg: '비밀번호가 성공적으로 변경되었습니다.');
      await _logoutAndRedirectToLogin(); // 비밀번호 변경 후 로그아웃 및 로그인 화면으로 이동
    } else {
      Fluttertoast.showToast(
          msg: '업데이트에 실패했습니다. (상태 코드: ${response.statusCode})');
    }
  }

  Future<void> _logoutAndRedirectToLogin() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token'); // JWT 토큰 삭제
    Navigator.of(context)
        .pushNamedAndRemoveUntil('/login', (route) => false); // 로그인 화면으로 이동
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: Text(
          '내 정보 수정',
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (userName != null &&
                name != null &&
                birthday != null &&
                gender != null)
              UserInfoCard(
                userName: userName!,
                name: name!,
                birthday: birthday!,
                gender: gender!,
              ),
            PasswordUpdateForm(
              passwordController: passwordController,
              confirmPasswordController: confirmPasswordController,
              onUpdate: _updateUserInfo,
            ),
          ],
        ),
      ),
    );
  }
}

class UserInfoCard extends StatelessWidget {
  final String userName;
  final String name;
  final String birthday;
  final String gender;

  const UserInfoCard({
    Key? key,
    required this.userName,
    required this.name,
    required this.birthday,
    required this.gender,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 3,
      shadowColor: Colors.grey[300],
      margin: const EdgeInsets.only(bottom: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildUserInfoRow(Icons.account_circle, '아이디', userName),
            SizedBox(height: 10),
            _buildUserInfoRow(Icons.person, '이름', name),
            SizedBox(height: 10),
            _buildUserInfoRow(Icons.cake, '생일', birthday),
            SizedBox(height: 10),
            _buildUserInfoRow(Icons.wc, '성별', gender),
          ],
        ),
      ),
    );
  }

  Widget _buildUserInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.green, size: 24),
        SizedBox(width: 10),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 16,
              color: Colors.black54,
            ),
          ),
        ),
      ],
    );
  }
}

class PasswordUpdateForm extends StatelessWidget {
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final VoidCallback onUpdate;

  const PasswordUpdateForm({
    Key? key,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.onUpdate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '비밀번호 변경',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 16),
          _buildTextField(
            controller: passwordController,
            labelText: '새 비밀번호',
            obscureText: true,
          ),
          SizedBox(height: 16),
          _buildTextField(
            controller: confirmPasswordController,
            labelText: '비밀번호 확인',
            obscureText: true,
          ),
          SizedBox(height: 24),
          Center(
            child: ElevatedButton(
              onPressed: onUpdate,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16.0, horizontal: 48.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                elevation: 5,
              ),
              child: Text(
                '정보 수정',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    bool obscureText = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: TextStyle(color: Colors.black87, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        filled: true,
        fillColor: Colors.grey[100],
        contentPadding: EdgeInsets.symmetric(vertical: 18.0, horizontal: 16.0),
      ),
    );
  }
}
