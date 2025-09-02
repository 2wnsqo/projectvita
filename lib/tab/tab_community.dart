import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import './comment_page.dart'; // CommentsPage 임포트
import './write_post.dart'; // 글쓰기 페이지 임포트

class TabCommunity extends StatefulWidget {
  @override
  _TabCommunityState createState() => _TabCommunityState();
}

class _TabCommunityState extends State<TabCommunity>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? token;
  int? userId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _getUserId(); // 사용자 ID를 가져옵니다.
  }

  // JWT 토큰 로드 및 사용자 ID 가져오기
  Future<void> _getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('jwt_token'); // JWT 토큰 가져오기

    if (token == null) {
      print('JWT 토큰이 null입니다'); // 디버깅용
      return; // 예외 발생 대신 함수 종료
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
        if (data['user_id'] != null) {
          setState(() {
            userId = data['user_id'];
          });
        } else {
          print('user_id가 응답에 없습니다: $data');
        }
      } else {
        print(
            'API 호출 실패: 상태 코드 ${response.statusCode}, 응답 본문: ${response.body}');
      }
    } catch (e) {
      print('사용자 정보를 가져오는 중 오류 발생: $e');
    }
  }

  // 게시글 목록 가져오기
  Future<List<dynamic>> fetchPosts(String category) async {
    if (userId == null) {
      await _getUserId();
      if (userId == null) {
        throw Exception('사용자 ID를 가져올 수 없습니다.');
      }
    }

    final url = category == '내가 쓴 글'
        ? 'http://10.10.10.150:5000/my_posts/$userId'
        : 'http://10.10.10.150:5000/posts';

    try {
      final response = await http.get(Uri.parse(url), headers: {
        'Authorization': 'Bearer $token', // JWT 토큰 추가
      });
      if (response.statusCode == 200) {
        List<dynamic> posts = jsonDecode(response.body);
        return posts.reversed.toList(); // 내림차순으로 게시글 정렬
      } else {
        throw Exception('게시글을 불러오지 못했습니다. 상태 코드: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('게시글을 불러오는 중 오류 발생: $e');
    }
  }

  // 게시글 삭제
  Future<void> deletePost(int postId) async {
    try {
      final response = await http.delete(
        Uri.parse('http://10.10.10.150:5000/delete_post/$postId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        setState(() {}); // 삭제 후 화면 갱신
        Get.snackbar('Success', 'Post deleted successfully',
            backgroundColor: Colors.green, colorText: Colors.white);
      } else {
        throw Exception('게시글 삭제 실패: 상태 코드 ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('게시글 삭제 중 오류 발생: $e');
    }
  }

  // 게시글 수정
  Future<void> updatePost(int postId, String title, String content) async {
    try {
      final response = await http.put(
        Uri.parse('http://10.10.10.150:5000/update_post/$postId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'title': title,
          'content': content,
          'user_id': userId,
        }),
      );

      if (response.statusCode == 200) {
        setState(() {
          // 수정 성공 후 화면 갱신
        });
        Get.snackbar('Success', 'Post updated successfully',
            backgroundColor: Colors.green, colorText: Colors.white);
      } else {
        throw Exception('게시글 수정 실패: 상태 코드 ${response.statusCode}');
      }
    } catch (e) {
      print('게시글 수정 중 오류 발생: $e');
      Get.snackbar('Error', 'Failed to update post: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("커뮤니티",
            style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false, // 뒤로가기 버튼 비활성화
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: "전체 게시글"),
            Tab(text: "내가 쓴 글"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPostList('전체 게시글'),
          _buildPostList('내가 쓴 글'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(WritePost()), // 글쓰기 페이지로 이동
        child: Icon(Icons.add, color: Colors.white), // 아이콘 색상을 흰색으로 변경
        backgroundColor: Colors.green,
      ),
    );
  }

  FutureBuilder<List<dynamic>> _buildPostList(String category) {
    return FutureBuilder<List<dynamic>>(
      future: fetchPosts(category),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.green));
        } else if (snapshot.hasError) {
          return Center(child: Text("게시글을 불러오는 데 실패하였습니다. ${snapshot.error}"));
        } else {
          final posts = snapshot.data!;
          if (posts.isEmpty) {
            return Center(child: Text("게시글이 없습니다."));
          }
          return ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              return _buildPostCard(post);
            },
          );
        }
      },
    );
  }

  Card _buildPostCard(dynamic post) {
    final isMyPost = post['user_id'] == userId;

    return Card(
      elevation: 8,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () {
          Get.to(CommentsPage(
            postId: post['id'],
            postTitle: post['title'],
          ));
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                post['title'],
                style: TextStyle(
                    color: Colors.green[800],
                    fontWeight: FontWeight.bold,
                    fontSize: 20),
              ),
              SizedBox(height: 8),
              if (post['image_url'] != null && post['image_url'].isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    post['image_url'],
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: 200,
                    errorBuilder: (context, error, stackTrace) {
                      return Text('이미지를 불러오는 중 문제가 발생했습니다.');
                    },
                  ),
                ),
              SizedBox(height: 8),
              Text(post['content'],
                  style: TextStyle(fontSize: 16), textAlign: TextAlign.justify),
              SizedBox(height: 8),
              if (isMyPost)
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => _showUpdateDialog(
                          post['id'], post['title'], post['content']),
                      child: Text("수정", style: TextStyle(color: Colors.blue)),
                    ),
                    TextButton(
                      onPressed: () => deletePost(post['id']),
                      child: Text("삭제", style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              SizedBox(height: 8),
              Text(
                '작성자: ${post['username']}',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              Text(
                '작성일: ${post['created_at'].split('T')[0]}',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 게시글 수정 다이얼로그
  void _showUpdateDialog(
      int postId, String currentTitle, String currentContent) {
    TextEditingController titleController =
        TextEditingController(text: currentTitle);
    TextEditingController contentController =
        TextEditingController(text: currentContent);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("게시글 수정"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(labelText: '제목'),
              ),
              TextField(
                controller: contentController,
                decoration: InputDecoration(labelText: '내용'),
                maxLines: 5,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                updatePost(
                    postId, titleController.text, contentController.text);
                Navigator.pop(context); // 다이얼로그 닫기
              },
              child: Text("수정"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context), // 다이얼로그 닫기
              child: Text("취소"),
            ),
          ],
        );
      },
    );
  }
}
