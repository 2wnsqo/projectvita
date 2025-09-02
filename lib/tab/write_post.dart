import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../screens/screen_index.dart'; // IndexScreen 임포트

class WritePost extends StatefulWidget {
  final int? postId;
  final bool isEditing;
  final String? title;
  final String? content;

  WritePost({this.postId, this.isEditing = false, this.title, this.content});

  @override
  _WritePostState createState() => _WritePostState();
}

class _WritePostState extends State<WritePost> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController contentController = TextEditingController();
  String? token;
  int? userId;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      titleController.text = widget.title ?? '';
      contentController.text = widget.content ?? '';
    }
    fetchUser(); // 사용자 ID를 가져옴
  }

  Future<void> fetchUser() async {
    token = await getToken(); // JWT 토큰 가져오기
    if (token == null) {
      print('JWT 토큰이 null입니다');
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('http://10.10.10.150:5000/user'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          userId = int.tryParse(data['user_id'].toString()) ?? 0;
        });
      } else {
        print('API 호출 실패: ${response.body}');
      }
    } catch (e) {
      print('사용자 정보를 가져오는 중 오류 발생: $e');
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  Future<void> createPost() async {
    final jwtToken = await getToken();
    final response = await http.post(
      Uri.parse('http://10.10.10.150:5000/create_post'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $jwtToken",
      },
      body: jsonEncode({
        'title': titleController.text,
        'content': contentController.text,
        'user_id': userId.toString(),
      }),
    );

    if (response.statusCode == 200) {
      Get.snackbar('성공', '게시글이 성공적으로 작성되었습니다.',
          backgroundColor: Colors.green, colorText: Colors.white);

      // 커뮤니티 탭 활성화 (인덱스 3 전달)
      Get.off(() => IndexScreen(userId: userId.toString()), arguments: 3);
    } else {
      Get.snackbar('오류', '게시글 작성에 실패했습니다. 다시 시도하세요.',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> updatePost() async {
    final jwtToken = await getToken();
    final response = await http.put(
      Uri.parse('http://10.10.10.150:5000/update_post/${widget.postId}'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $jwtToken",
      },
      body: jsonEncode({
        'title': titleController.text,
        'content': contentController.text,
      }),
    );

    if (response.statusCode == 200) {
      Get.snackbar('성공', '게시글이 성공적으로 수정되었습니다.',
          backgroundColor: Colors.green, colorText: Colors.white);

      // 커뮤니티 탭 활성화 (인덱스 3 전달)
      Get.off(() => IndexScreen(userId: userId.toString()), arguments: 3);
    } else {
      Get.snackbar('오류', '게시글 수정에 실패했습니다.',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? '글 수정' : '글 작성',
            style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.green,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Get.back();
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('제목', style: TextStyle(fontSize: 16)),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: '제목을 입력하세요',
                ),
              ),
              SizedBox(height: 16),
              Text('내용', style: TextStyle(fontSize: 16)),
              TextField(
                controller: contentController,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: '내용을 입력하세요',
                ),
              ),
              SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: () async {
                    if (widget.isEditing) {
                      await updatePost();
                    } else {
                      await createPost();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(widget.isEditing ? '수정' : '작성'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
