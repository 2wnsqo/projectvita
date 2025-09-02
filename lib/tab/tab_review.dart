import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_application_1/tab/review_comment.dart';
import 'create_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';
import '../screens/screen_index.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

class TabReview extends StatefulWidget {
  @override
  _TabReviewState createState() => _TabReviewState();
}

class _TabReviewState extends State<TabReview>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int? userId;
  String? token;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _getUserId();
  }

  Future<void> _getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token = prefs.getString('jwt_token');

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
          userId = data['user_id'];
        });
      } else {
        print('API 호출 실패: ${response.statusCode}, 응답 본문: ${response.body}');
      }
    } catch (e) {
      print('사용자 정보를 가져오는 중 오류 발생: $e');
    }
  }

  Future<List<dynamic>> fetchReviews(String category) async {
    if (userId == null) {
      await _getUserId();
      if (userId == null) {
        throw Exception('사용자 ID를 가져올 수 없습니다.');
      }
    }

    final url = category == '내가 쓴 글'
        ? 'http://10.10.10.150:5000/my_reviews/$userId'
        : 'http://10.10.10.150:5000/reviews';

    try {
      final response = await http.get(Uri.parse(url), headers: {
        'Authorization': 'Bearer $token',
      });
      if (response.statusCode == 200) {
        List<dynamic> reviews = jsonDecode(response.body);
        reviews = reviews.reversed.toList();
        return reviews;
      } else {
        throw Exception('리뷰를 불러오지 못했습니다. 상태 코드: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('리뷰를 불러오는 중 오류 발생: $e');
    }
  }

  Future<void> deleteReview(int reviewId) async {
    try {
      final response = await http.delete(
        Uri.parse('http://10.10.10.150:5000/delete_review/$reviewId'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        setState(() {});
      } else {
        throw Exception('리뷰 삭제 실패: 상태 코드 ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('리뷰 삭제 중 오류 발생: $e');
    }
  }

  Future<void> updateReview(int reviewId, String title, String content) async {
    try {
      final response = await http.put(
        Uri.parse('http://10.10.10.150:5000/update_review/$reviewId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode({'title': title, 'content': content}),
      );

      if (response.statusCode == 200) {
        setState(() {});
      } else {
        throw Exception('리뷰 수정 실패: 상태 코드 ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('리뷰 수정 중 오류 발생: $e');
    }
  }

  void _navigateToUpdateReview(
      int reviewId, String title, String content, String? imageUrl) {
    Get.to(UpdateReview(
      reviewId: reviewId,
      initialTitle: title,
      initialContent: content,
      initialImageUrl: imageUrl,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("영양제 Review",
            style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false, // 뒤로가기 버튼 비활성화
        bottom: TabBar(
          controller: _tabController,
          tabs: [Tab(text: "전체 글"), Tab(text: "내가 쓴 글")],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildReviewList('전체 글'), _buildReviewList('내가 쓴 글')],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(CreateReview()),
        child: Icon(Icons.add, color: Colors.white),
        backgroundColor: Colors.green,
      ),
    );
  }

  FutureBuilder<List<dynamic>> _buildReviewList(String category) {
    return FutureBuilder<List<dynamic>>(
      future: fetchReviews(category),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.green));
        } else if (snapshot.hasError) {
          return Center(child: Text("리뷰를 불러오는 데 실패하였습니다. ${snapshot.error}"));
        } else {
          final reviews = snapshot.data!;
          if (reviews.isEmpty) {
            return Center(child: Text("리뷰가 없습니다."));
          }
          return ListView.builder(
            itemCount: reviews.length,
            itemBuilder: (context, index) {
              final review = reviews[index];
              return _buildReviewCard(review);
            },
          );
        }
      },
    );
  }

  Card _buildReviewCard(dynamic review) {
    final isMyReview = review['user_id'] == userId;

    return Card(
      elevation: 8,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () {
          Get.to(ReviewComment(
            reviewId: review['id'],
            reviewTitle: review['title'],
            userId: userId.toString(),
          ));
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(review['title'],
                  style: TextStyle(
                      color: Colors.green[800],
                      fontWeight: FontWeight.bold,
                      fontSize: 20)),
              SizedBox(height: 8),
              if (review['image_url'] != null && review['image_url'].isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    review['image_url'],
                    fit: BoxFit.contain,
                    width: double.infinity,
                    loadingBuilder: (BuildContext context, Widget child,
                        ImageChunkEvent? loadingProgress) {
                      if (loadingProgress == null) {
                        return child;
                      } else {
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        );
                      }
                    },
                    errorBuilder: (BuildContext context, Object error,
                        StackTrace? stackTrace) {
                      return const Icon(
                        Icons.error,
                        color: Colors.red,
                        size: 50,
                      );
                    },
                  ),
                ),
              SizedBox(height: 8),
              Text(review['content'],
                  style: TextStyle(fontSize: 16), textAlign: TextAlign.justify),
              SizedBox(height: 8),
              if (isMyReview)
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => _navigateToUpdateReview(
                          review['id'],
                          review['title'],
                          review['content'],
                          review['image_url']),
                      child: Text("수정", style: TextStyle(color: Colors.blue)),
                    ),
                    TextButton(
                      onPressed: () => deleteReview(review['id']),
                      child: Text("삭제", style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              SizedBox(height: 8),
              Text('작성자: ${review['username']}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600])),
              Text('작성일: ${review['created_at'].split('T')[0]}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600])),
            ],
          ),
        ),
      ),
    );
  }
}

class UpdateReview extends StatefulWidget {
  final int reviewId;
  final String initialTitle;
  final String initialContent;
  final String? initialImageUrl;

  const UpdateReview({
    required this.reviewId,
    required this.initialTitle,
    required this.initialContent,
    this.initialImageUrl,
  });

  @override
  _UpdateReviewState createState() => _UpdateReviewState();
}

class _UpdateReviewState extends State<UpdateReview> {
  Uint8List? _selectedImage;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _reviewController = TextEditingController();
  String? token;
  int? userId;
  bool _removeImage = false;

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.initialTitle;
    _reviewController.text = widget.initialContent;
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
        _removeImage = false;
      });
    }
  }

  Future<void> _submitReview() async {
    if (_titleController.text.isEmpty || _reviewController.text.isEmpty) {
      Get.snackbar('오류', '제목과 내용을 모두 입력해야 합니다.');
      return;
    }

    final request = http.MultipartRequest(
      'PUT',
      Uri.parse('http://10.10.10.150:5000/update_review/${widget.reviewId}'),
    );

    request.headers['Authorization'] = 'Bearer $token';
    request.fields['title'] = _titleController.text;
    request.fields['content'] = _reviewController.text;

    if (_removeImage) {
      request.fields['remove_image'] = 'true';
    }

    if (_selectedImage != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'image',
        _selectedImage!,
        filename: 'new_image.jpg',
      ));
    }

    try {
      final response = await request.send();
      final responseBody = await http.Response.fromStream(response);

      if (responseBody.statusCode == 200 || responseBody.statusCode == 201) {
        Get.snackbar('성공', '리뷰가 성공적으로 수정되었습니다.');
        Get.off(() => IndexScreen(userId: userId.toString()), arguments: 1);
      } else {
        print(
            '리뷰 수정 실패: ${responseBody.statusCode}, 응답 본문: ${responseBody.body}');
        Get.snackbar('오류', '리뷰 수정에 실패하였습니다: ${responseBody.body}');
      }
    } catch (e) {
      Get.snackbar('오류', '리뷰 수정 중 오류 발생: $e');
    }
  }

  void _clearImage() {
    setState(() {
      _selectedImage = null;
      _removeImage = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("리뷰 수정",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                    foregroundColor: Colors.white),
                child: Text("이미지 선택"),
              ),
              if (widget.initialImageUrl != null &&
                  _selectedImage == null &&
                  !_removeImage)
                Column(
                  children: [
                    Image.network(
                      widget.initialImageUrl!,
                      height: 150,
                      width: 150,
                      fit: BoxFit.cover,
                    ),
                    TextButton(
                      onPressed: _clearImage,
                      child:
                          Text('이미지 삭제', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              if (_selectedImage != null)
                Column(
                  children: [
                    SizedBox(height: 10),
                    Image.memory(
                      _selectedImage!,
                      height: 150,
                      width: 150,
                      fit: BoxFit.cover,
                    ),
                  ],
                ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitReview,
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white),
                child: Text("리뷰 수정하기"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
