import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import './tab_my_info.dart'; // 실제 MyInfoPage 파일 경로로 변경

class TabSetting extends StatefulWidget {
  @override
  _TabSettingState createState() => _TabSettingState();
}

class _TabSettingState extends State<TabSetting> {
  String? name; // 사용자 이름을 위한 변수 추가
  String? token;

  @override
  void initState() {
    super.initState();
    _getToken();
  }

  Future<void> _getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token = prefs.getString('jwt_token');
    await _getUserInfo();
  }

  Future<void> _getUserInfo() async {
    if (token == null) return;

    try {
      final response = await http.get(
        Uri.parse('http://10.10.10.150:5000/user'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          name = data['name']; // JSON 응답에서 name 가져오기
        });
      } else {
        print('API 호출 실패: ${response.statusCode}, ${response.body}');
      }
    } catch (e) {
      print('사용자 정보를 가져오는 중 오류 발생: $e');
    }
  }

  Future<void> _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    Get.offNamed('/login');
  }

  Future<void> _deleteAccount() async {
    if (token == null) return;

    try {
      final response = await http.delete(
        Uri.parse('http://10.10.10.150:5000/user'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        print('계정이 성공적으로 삭제되었습니다.');
        await _logout();
      } else {
        print('계정 삭제 실패: ${response.statusCode}, ${response.body}');
      }
    } catch (e) {
      print('계정 삭제 중 오류 발생: $e');
    }
  }

  void _showDeleteConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('계정 삭제'),
        content: Text('정말로 계정을 삭제하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('취소', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _deleteAccount();
            },
            child: Text('삭제', style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '설정',
          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        iconTheme: IconThemeData(color: Colors.green),
        elevation: 2,
        automaticallyImplyLeading: false, // 뒤로가기 버튼 비활성화
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              CircleAvatar(
                radius: 60,
                backgroundColor: Colors.green.shade200,
                child: Icon(Icons.person, size: 60, color: Colors.white),
              ),
              SizedBox(height: 20),
              Text(
                name != null ? '안녕하세요, $name님!' : '로딩 중...',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade800,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 40),
              _buildCardButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => MyInfoPage()),
                  );
                },
                icon: Icons.edit,
                text: '내 정보 수정',
                color: Colors.blueAccent,
              ),
              SizedBox(height: 15),
              _buildCardButton(
                onPressed: _logout,
                icon: Icons.logout,
                text: '로그아웃',
                color: Colors.orangeAccent,
              ),
              SizedBox(height: 15),
              _buildCardButton(
                onPressed: _showDeleteConfirmationDialog,
                icon: Icons.delete,
                text: '계정 탈퇴',
                color: Colors.redAccent,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardButton({
    required VoidCallback onPressed,
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 4,
      margin: EdgeInsets.symmetric(horizontal: 16),
      child: ListTile(
        onTap: onPressed,
        leading: CircleAvatar(
          backgroundColor: color,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(
          text,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        trailing: Icon(Icons.arrow_forward_ios, color: Colors.grey),
      ),
    );
  }
}
