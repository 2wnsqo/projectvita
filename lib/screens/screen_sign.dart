import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({Key? key}) : super(key: key);

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final formKey = GlobalKey<FormState>();
  final idController = TextEditingController();
  final userNameController = TextEditingController();
  final passwordController = TextEditingController();
  final birthYearController = TextEditingController();
  final birthMonthController = TextEditingController();
  final birthDayController = TextEditingController();

  String? selectedGender;
  List<String> genders = ['남자', '여자'];

  bool _isPasswordVisible = false; // 비밀번호 가시성 토글

  @override
  void dispose() {
    idController.dispose();
    userNameController.dispose();
    passwordController.dispose();
    birthYearController.dispose();
    birthMonthController.dispose();
    birthDayController.dispose();
    super.dispose();
  }

  // 회원가입 요청
  Future<void> registerUser() async {
    if (formKey.currentState!.validate()) {
      if (selectedGender == null) {
        Fluttertoast.showToast(msg: "성별을 선택하세요");
        return;
      }

      final birthday =
          "${birthYearController.text.padLeft(4, '0')}-${birthMonthController.text.padLeft(2, '0')}-${birthDayController.text.padLeft(2, '0')}";

      final requestBody = {
        'username': idController.text.trim(),
        'password': passwordController.text.trim(),
        'name': userNameController.text.trim(),
        'birthday': birthday,
        'gender': selectedGender,
      };

      print("회원가입 요청 데이터: $requestBody"); // 터미널에 전송 데이터 출력

      try {
        var response = await http
            .post(
          Uri.parse('http://10.10.10.150:5000/signup'),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(requestBody),
        )
            .timeout(const Duration(seconds: 10), onTimeout: () {
          Fluttertoast.showToast(msg: "서버 응답 시간 초과");
          return http.Response('Error', 500);
        });

        if (response.statusCode == 200) {
          var responseBody = jsonDecode(response.body);
          if (responseBody['success'] == true) {
            Fluttertoast.showToast(msg: "회원가입 성공");
            Get.offNamed('/login'); // 로그인 화면으로 이동
          } else {
            Fluttertoast.showToast(msg: responseBody['message']);
          }
        } else {
          Fluttertoast.showToast(msg: "회원가입 실패: ${response.statusCode}");
        }
      } catch (e) {
        Fluttertoast.showToast(msg: "오류 발생: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white, // 상단바 배경색을 흰색으로 설정
        elevation: 0, // 그림자 제거
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,
              color: Colors.green), // 뒤로가기 버튼을 초록색으로 설정
          onPressed: () {
            Get.back(); // 뒤로가기 기능
          },
        ),
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 25.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  '회원가입',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.green, // 회원가입 텍스트를 초록색으로 설정
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  '저희와 함께 해주셔서 감사합니다',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                const SizedBox(height: 40),
                Form(
                  key: formKey,
                  child: Column(
                    children: [
                      _buildTextField(
                        controller: userNameController,
                        hintText: '사용자 이름',
                        icon: Icons.person,
                        validator: (val) =>
                            val!.isEmpty ? "사용자 이름을 입력하세요" : null,
                      ),
                      const SizedBox(height: 15),
                      _buildTextField(
                        controller: idController,
                        hintText: 'ID',
                        icon: Icons.account_circle,
                        validator: (val) => val!.isEmpty ? "ID를 입력하세요" : null,
                      ),
                      const SizedBox(height: 15),
                      _buildPasswordField(),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: GestureDetector(
                              onTap: () async {
                                int? selectedYear = await _selectNumber(
                                    context, 1900, DateTime.now().year, '출생년도');
                                if (selectedYear != null) {
                                  birthYearController.text =
                                      selectedYear.toString();
                                }
                              },
                              child: AbsorbPointer(
                                child: _buildTextField(
                                  controller: birthYearController,
                                  hintText: '출생년도',
                                  icon: Icons.calendar_today,
                                  validator: (val) =>
                                      val!.isEmpty ? "출생년도를 입력하세요" : null,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 1,
                            child: GestureDetector(
                              onTap: () async {
                                int? selectedMonth =
                                    await _selectNumber(context, 1, 12, '월');
                                if (selectedMonth != null) {
                                  birthMonthController.text =
                                      selectedMonth.toString().padLeft(2, '0');
                                }
                              },
                              child: AbsorbPointer(
                                child: _buildTextField(
                                  controller: birthMonthController,
                                  hintText: '월',
                                  icon: null,
                                  validator: (val) =>
                                      val!.isEmpty ? "월을 입력하세요" : null,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 1,
                            child: GestureDetector(
                              onTap: () async {
                                int? selectedDay =
                                    await _selectNumber(context, 1, 31, '일');
                                if (selectedDay != null) {
                                  birthDayController.text =
                                      selectedDay.toString().padLeft(2, '0');
                                }
                              },
                              child: AbsorbPointer(
                                child: _buildTextField(
                                  controller: birthDayController,
                                  hintText: '일',
                                  icon: null,
                                  validator: (val) =>
                                      val!.isEmpty ? "일을 입력하세요" : null,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      _buildDropdownField(),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                _buildSignupButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<int?> _selectNumber(
      BuildContext context, int min, int max, String title) async {
    return await showDialog<int>(
      context: context,
      builder: (BuildContext context) {
        int selectedValue = min;
        return AlertDialog(
          title: Text(title),
          content: Container(
            height: 200,
            child: Column(
              children: [
                Expanded(
                  child: ListWheelScrollView.useDelegate(
                    itemExtent: 50,
                    perspective: 0.005,
                    diameterRatio: 2.0,
                    physics: FixedExtentScrollPhysics(),
                    onSelectedItemChanged: (index) {
                      selectedValue = min + index;
                    },
                    childDelegate: ListWheelChildBuilderDelegate(
                      builder: (context, index) {
                        if (index >= 0 && index < (max - min + 1)) {
                          return Center(
                            child: Text(
                              (min + index).toString(),
                              style:
                                  TextStyle(fontSize: 24, color: Colors.black),
                            ),
                          );
                        }
                        return null;
                      },
                      childCount: max - min + 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('취소', style: TextStyle(color: Colors.red)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('확인', style: TextStyle(color: Colors.green)),
              onPressed: () {
                Navigator.of(context).pop(selectedValue);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    IconData? icon,
    bool obscureText = false,
    String? Function(String?)? validator,
    void Function()? onTap,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      validator: validator,
      onTap: onTap,
      readOnly: onTap != null,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: icon != null ? Icon(icon, color: Colors.green) : null,
        filled: true,
        fillColor: Colors.grey[200],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 18.0, horizontal: 12.0),
      ),
      style: TextStyle(fontSize: 16),
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: passwordController,
      obscureText: !_isPasswordVisible,
      validator: (val) {
        if (val!.isEmpty) return "비밀번호를 입력하세요";
        if (val.length < 6) return "비밀번호는 최소 6자 이상이어야 합니다.";
        return null;
      },
      decoration: InputDecoration(
        hintText: '비밀번호',
        prefixIcon: Icon(Icons.lock, color: Colors.green),
        suffixIcon: IconButton(
          icon: Icon(
            _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
            color: Colors.green,
          ),
          onPressed: () {
            setState(() {
              _isPasswordVisible = !_isPasswordVisible;
            });
          },
        ),
        filled: true,
        fillColor: Colors.grey[200],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 18.0, horizontal: 20.0),
      ),
    );
  }

  Widget _buildDropdownField() {
    return DropdownButtonFormField<String>(
      value: selectedGender,
      decoration: InputDecoration(
        hintText: '성별 선택',
        prefixIcon: Icon(Icons.wc, color: Colors.green),
        filled: true,
        fillColor: Colors.grey[200],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 18.0, horizontal: 20.0),
      ),
      items: genders.map((String gender) {
        return DropdownMenuItem<String>(
          value: gender,
          child: Row(
            children: [
              Icon(
                gender == '남자' ? Icons.male : Icons.female,
                color: gender == '남자' ? Colors.blue : Colors.pink,
              ),
              const SizedBox(width: 10),
              Text(
                gender,
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedGender = value;
        });
      },
      validator: (value) => value == null ? "성별을 선택하세요" : null,
    );
  }

  Widget _buildSignupButton() {
    return GestureDetector(
      onTap: () {
        if (formKey.currentState!.validate()) {
          registerUser();
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: Colors.green, // 배경을 초록색으로 설정
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 5,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: const Center(
          child: Text(
            '회원가입',
            style: TextStyle(
              color: Colors.white, // 텍스트를 흰색으로 설정
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
