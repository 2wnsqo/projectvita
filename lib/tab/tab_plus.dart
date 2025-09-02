import 'dart:io' as io; // 이 부분 추가
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:async/async.dart';
import 'dart:convert';
import 'tab_plusplus.dart';

class TabPlus extends StatefulWidget {
  @override
  _TabPlusState createState() => _TabPlusState();
}

class _TabPlusState extends State<TabPlus> {
  dynamic _image;
  String? _extractedText;
  final picker = ImagePicker();
  bool _isLoading = false; // 로딩 상태 추가

  Future<void> getImage(bool isCamera) async {
    if (kIsWeb) {
      // 웹에서 이미지 선택
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _image = pickedFile;
        });
      }
    } else {
      // 모바일에서 이미지 선택
      final pickedFile = await picker.pickImage(
          source: isCamera ? ImageSource.camera : ImageSource.gallery);

      if (pickedFile != null) {
        setState(() {
          _image = io.File(pickedFile.path); // Mobile
        });
      } else {
        print('No image selected.');
      }
    }
  }

  Future<void> uploadImage(dynamic image) async {
    if (image == null) return; // 이미지가 없으면 종료
    setState(() {
      _isLoading = true; // 로딩 시작
    });

    try {
      var uri = Uri.parse("http://10.10.10.150:5000/upload");
      var request = http.MultipartRequest("POST", uri);

      if (kIsWeb) {
        // 웹에서 파일 업로드
        var bytes = await image.readAsBytes();
        var multipartFile =
            http.MultipartFile.fromBytes('file', bytes, filename: 'image.png');
        request.files.add(multipartFile);
      } else {
        // 모바일에서 파일 업로드
        var stream = http.ByteStream(
            DelegatingStream.typed((image as io.File).openRead()));
        var length = await (image as io.File).length();

        var multipartFile = http.MultipartFile('file', stream, length,
            filename: basename((image as io.File).path));
        request.files.add(multipartFile);
      }

      var response = await request.send();

      if (response.statusCode == 200) {
        var responseBody = await response.stream.bytesToString();
        var data = jsonDecode(responseBody);
        setState(() {
          _extractedText = data['extracted_text'];
        });
        print("Image uploaded successfully. Extracted text: $_extractedText");
      } else {
        print("Image upload failed with status code: ${response.statusCode}");
      }
    } catch (e) {
      print("Error uploading image: $e");
    } finally {
      setState(() {
        _isLoading = false; // 로딩 종료
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(
        '사진 선택하기',
        style: TextStyle(color: Colors.green), // 제목 색상을 초록색으로 설정
      )
          // AppBar 배경색을 흰색으로 설정 (선택 사항)
          ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center, // 중앙 정렬
          children: <Widget>[
            _image == null
                ? Text('사진이 없습니다')
                : Image.file(
                    _image as io.File,
                    width: MediaQuery.of(context).size.width * 0.8,
                    height: MediaQuery.of(context).size.height * 0.4,
                    fit: BoxFit.contain,
                  ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => getImage(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green, // 버튼 배경색을 초록색으로 설정
              ),
              child: Text(
                '카메라를 통해 사진 찍기',
                style: TextStyle(color: Colors.white), // 텍스트 색상을 흰색으로 설정
              ),
            ),
            ElevatedButton(
              onPressed: () => getImage(false),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green, // 버튼 배경색을 초록색으로 설정
              ),
              child: Text(
                '갤러리에서 사진 고르기',
                style: TextStyle(color: Colors.white), // 텍스트 색상을 흰색으로 설정
              ),
            ),
            _image != null
                ? ElevatedButton(
                    onPressed: () {
                      uploadImage(_image).then((_) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TapPlusPlus(
                                extractedText:
                                    _extractedText ?? 'No text extracted'),
                          ),
                        );
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green, // 버튼 배경색을 초록색으로 설정
                    ),
                    child: Text(
                      '사진 결정',
                      style: TextStyle(color: Colors.white), // 텍스트 색상을 흰색으로 설정
                    ),
                  )
                : Container(),
            SizedBox(height: 20),
            _isLoading // 로딩 상태에 따라 로딩 인디케이터 표시
                ? CircularProgressIndicator()
                : Container(),
            // 이 부분을 주석 처리하거나 삭제하여 추출된 문자를 표시하지 않도록 합니다.
            // _extractedText != null
            //     ? Text('추출된 문자: \n $_extractedText')
            //     : Container(),
          ],
        ),
      ),
    );
  }
}
