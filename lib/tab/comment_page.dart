import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class CommentsPage extends StatefulWidget {
  final int postId;
  final String postTitle;

  CommentsPage({required this.postId, required this.postTitle});

  @override
  _CommentsPageState createState() => _CommentsPageState();
}

class _CommentsPageState extends State<CommentsPage> {
  final TextEditingController _commentController = TextEditingController();
  List<dynamic> comments = [];
  String? token;
  int? userId;

  @override
  void initState() {
    super.initState();
    _getUserIdAndFetchComments();
  }

  Future<void> _getUserIdAndFetchComments() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token = prefs.getString('jwt_token');

    if (token == null) {
      print('JWT 토큰이 null입니다');
      Get.snackbar('오류', '로그인이 필요합니다.');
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
          userId = data['user_id'];
        });
        print("User ID: $userId"); // 디버깅용
        fetchComments();
      } else {
        print('API 호출 실패: 상태 코드 ${response.statusCode}');
        Get.snackbar('오류', '사용자 정보를 가져오지 못했습니다.');
      }
    } catch (e) {
      print('사용자 정보를 가져오는 중 오류 발생: $e');
      Get.snackbar('오류', '사용자 정보를 가져오는 중 오류 발생: $e');
    }
  }

  String formatDate(String dateTime) {
    try {
      DateTime dt = DateTime.parse(dateTime);
      return '${dt.year}년 ${dt.month}월 ${dt.day}일 ${dt.hour}시 ${dt.minute}분';
    } catch (e) {
      print('날짜 포맷 변환 오류: $e');
      return '날짜 형식 오류';
    }
  }

  Future<void> fetchComments() async {
    try {
      final response = await http.get(
        Uri.parse('http://10.10.10.150:5000/comments/${widget.postId}'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        setState(() {
          comments = jsonDecode(response.body);
        });
        print("Comments fetched: $comments"); // 디버깅용
      } else {
        throw Exception('댓글을 불러오지 못했습니다. 상태 코드: ${response.statusCode}');
      }
    } catch (e) {
      Get.snackbar('오류', '댓글을 불러오는 중 오류 발생: $e');
    }
  }

  void addComment() async {
    final content = _commentController.text;
    if (content.isEmpty || userId == null || token == null) {
      Get.snackbar('오류', '내용을 입력하거나 로그인이 필요합니다.');
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('http://10.10.10.150:5000/create_comment'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'post_id': widget.postId,
          'user_id': userId,
          'content': content,
        }),
      );
      if (response.statusCode == 200) {
        _commentController.clear();
        fetchComments();
      } else {
        Get.snackbar('오류', '댓글을 추가하지 못했습니다. 상태 코드: ${response.statusCode}');
      }
    } catch (e) {
      Get.snackbar('오류', '댓글을 추가하는 중 오류 발생: $e');
    }
  }

  void deleteComment(int commentId) async {
    try {
      final response = await http.delete(
        Uri.parse('http://10.10.10.150:5000/delete_comment/$commentId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        fetchComments();
        Get.snackbar('성공', '댓글이 삭제되었습니다.');
      } else {
        Get.snackbar('오류', '댓글을 삭제하지 못했습니다. 상태 코드: ${response.statusCode}');
      }
    } catch (e) {
      Get.snackbar('오류', '댓글 삭제 중 오류 발생: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.postTitle,
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: comments.isNotEmpty
                  ? ListView.builder(
                      itemCount: comments.length,
                      itemBuilder: (context, index) {
                        final comment = comments[index];
                        print("Comment user ID: ${comment['user_id']}"); // 디버깅용
                        bool isMyComment = comment['user_id'] == userId;

                        return ListTile(
                          title: Text(comment['content']),
                          subtitle: Text('아이디: ${comment['username']}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(formatDate(comment['created_at'])),
                              if (isMyComment)
                                IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  onPressed: () {
                                    deleteComment(comment['id']);
                                  },
                                ),
                            ],
                          ),
                        );
                      },
                    )
                  : Center(child: Text('댓글이 없습니다.')),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _commentController,
                      decoration: InputDecoration(
                        hintText: '댓글을 입력하세요...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.send),
                    onPressed: addComment,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
