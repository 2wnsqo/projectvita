import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import '../screens/screen_index.dart';

class CreateReview extends StatefulWidget {
  @override
  _CreateReviewState createState() => _CreateReviewState();
}

class _CreateReviewState extends State<CreateReview> {
  Uint8List? _selectedImage;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _reviewController = TextEditingController();
  String? token;
  int? userId;

  @override
  void initState() {
    super.initState();
    fetchUser();
  }

  Future<void> fetchUser() async {
    token = await getToken();
    if (token == null) {
      print('JWT 토큰이 null입니다');
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('http://10.10.10.150:5000/user'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          userId = int.tryParse(data['user_id'].toString()) ?? 0;
        });
      } else if (response.statusCode == 401) {
        Get.snackbar('오류', 'JWT 토큰이 유효하지 않습니다. 다시 로그인 해주세요.');
      } else {
        print('API 호출 실패: ${response.statusCode}, 응답 본문: ${response.body}');
      }
    } catch (e) {
      print('사용자 정보를 가져오는 중 오류 발생: $e');
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  Future<void> _pickImage() async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final Uint8List imageData = await image.readAsBytes();
      setState(() {
        _selectedImage = imageData;
      });
    }
  }

  Future<void> _submitReview() async {
    if (_titleController.text.isEmpty || _reviewController.text.isEmpty) {
      Get.snackbar('오류', '제목과 내용을 모두 입력해야 합니다.');
      return;
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('http://10.10.10.150:5000/create_review'),
    );

    request.headers['Authorization'] = 'Bearer $token';
    request.fields['title'] = _titleController.text;
    request.fields['content'] = _reviewController.text;

    if (userId != null) {
      request.fields['user_id'] = userId.toString();
    }

    if (_selectedImage != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'image',
        _selectedImage!,
        filename: 'image.jpg',
      ));
    }

    try {
      final response = await request.send();
      final responseBody = await http.Response.fromStream(response);

      if (responseBody.statusCode == 200 || responseBody.statusCode == 201) {
        Get.snackbar('성공', '리뷰가 성공적으로 작성되었습니다.');

        // IndexScreen의 리뷰 탭(인덱스 1)으로 이동
        Get.off(() => IndexScreen(userId: userId.toString()), arguments: 1);
      } else {
        print(
            '리뷰 작성 실패: ${responseBody.statusCode}, 응답 본문: ${responseBody.body}');
        Get.snackbar('오류', '리뷰 작성에 실패하였습니다: ${responseBody.body}');
      }
    } catch (e) {
      Get.snackbar('오류', '리뷰 작성 중 오류 발생: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "리뷰 작성",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: SingleChildScrollView(
        // 스크롤 가능하도록 설정
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: _titleController,
                decoration: InputDecoration(labelText: "제목"),
              ),
              SizedBox(height: 10),
              TextField(
                controller: _reviewController,
                maxLines: 4,
                decoration: InputDecoration(labelText: "내용"),
              ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: _pickImage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: Text("이미지 선택"),
              ),
              if (_selectedImage != null) ...[
                SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                    maxHeight: 500, // 이미지 최대 높이를 늘려서 잘리는 문제를 해결
                  ),
                  child: InteractiveViewer(
                    child: Image.memory(
                      _selectedImage!,
                      fit: BoxFit.contain, // 이미지를 잘리지 않게 화면에 맞춤
                    ),
                  ),
                ),
              ],
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitReview,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: Text("리뷰 작성하기"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
