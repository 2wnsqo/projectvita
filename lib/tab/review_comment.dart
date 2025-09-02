import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ReviewComment extends StatefulWidget {
  final int reviewId;
  final String reviewTitle;
  final String userId; // 사용자 ID를 문자열로 저장

  ReviewComment({
    required this.reviewId,
    required this.reviewTitle,
    required this.userId,
  });

  @override
  _ReviewCommentState createState() => _ReviewCommentState();
}

class _ReviewCommentState extends State<ReviewComment> {
  final TextEditingController _reviewCommentController =
      TextEditingController();
  List<dynamic> comments = [];
  String? token;

  @override
  void initState() {
    super.initState();
    _loadToken();
    fetchReviewComments();
  }

  Future<void> _loadToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      token = prefs.getString('jwt_token');
    });
  }

  Future<void> fetchReviewComments() async {
    try {
      final response = await http.get(
        Uri.parse('http://10.10.10.150:5000/reviewcomments/${widget.reviewId}'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        setState(() {
          comments = jsonDecode(response.body);
        });
      } else {
        throw Exception('댓글을 불러오지 못했습니다. 상태 코드: ${response.statusCode}');
      }
    } catch (e) {
      Get.snackbar('오류', '댓글을 불러오는 중 오류가 발생했습니다: $e');
    }
  }

  void addComment() async {
    final content = _reviewCommentController.text;
    if (content.isEmpty) return;

    try {
      final response = await http.post(
        Uri.parse('http://10.10.10.150:5000/create_review_comment'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'review_id': widget.reviewId,
          'user_id': widget.userId,
          'content': content,
        }),
      );
      if (response.statusCode == 200) {
        _reviewCommentController.clear();
        fetchReviewComments();
      } else {
        Get.snackbar('오류', '댓글을 추가하지 못했습니다. 상태 코드: ${response.statusCode}');
      }
    } catch (e) {
      Get.snackbar('오류', '댓글 추가 중 오류가 발생했습니다: $e');
    }
  }

  void deleteComment(int commentId) async {
    if (widget.userId.isEmpty || token == null) {
      Get.snackbar('오류', '로그인 정보가 없습니다.');
      return;
    }

    try {
      final response = await http.delete(
        Uri.parse('http://10.10.10.150:5000/delete_review_comment/$commentId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        fetchReviewComments();
        Get.snackbar('성공', '댓글이 삭제되었습니다.');
      } else if (response.statusCode == 403) {
        Get.snackbar('권한 없음', '본인의 댓글만 삭제할 수 있습니다.');
      } else {
        Get.snackbar('오류', '댓글을 삭제하지 못했습니다. 상태 코드: ${response.statusCode}');
      }
    } catch (e) {
      Get.snackbar('오류', '댓글 삭제 중 오류가 발생했습니다: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.reviewTitle),
        backgroundColor: Colors.green,
        iconTheme: IconThemeData(color: Colors.white), // Back arrow color
        titleTextStyle: TextStyle(
          color: Colors.white, // Title color
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: comments.isNotEmpty
                ? ListView.builder(
                    itemCount: comments.length,
                    itemBuilder: (context, index) {
                      final comment = comments[index];
                      bool isMyComment =
                          comment['user_id'].toString() == widget.userId;

                      return ListTile(
                        title: Text(comment['content']),
                        subtitle: Text('아이디: ${comment['username']}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(comment['created_at'].split('T')[0]),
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
                  child: TextField(
                    controller: _reviewCommentController,
                    decoration: InputDecoration(
                      hintText: '댓글을 입력하세요...',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.grey[200],
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send, color: Colors.green),
                  onPressed: addComment,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
