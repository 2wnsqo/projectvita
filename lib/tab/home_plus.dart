import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class NutritionDetailPage extends StatefulWidget {
  final dynamic item;
  final int tonicNumber;

  NutritionDetailPage({required this.item, required this.tonicNumber});

  @override
  _NutritionDetailPageState createState() => _NutritionDetailPageState();
}

class _NutritionDetailPageState extends State<NutritionDetailPage> {
  final Map<String, TextEditingController> controllers = {};
  Map<String, dynamic> evaluationResults = {};
  String? gender;
  int? age;

  @override
  void initState() {
    super.initState();
    initializeControllers();
    fetchUserDetails();
  }

  void initializeControllers() {
    final nutrients = [
      'VitaminA',
      'VitaminD',
      'VitaminE',
      'VitaminK',
      'VitaminC',
      'Thiamine',
      'Riboflavin',
      'Niacin',
      'VitaminB6',
      'FolicAcid',
      'VitaminB12',
      'PantothenicAcid',
      'Biotin',
      'Calcium',
      'Phosphorus',
      'Sodium',
      'Chlorine',
      'Potassium',
      'Magnesium',
      'Iron',
      'Zinc',
      'Copper',
      'Fluorine',
      'Manganese',
      'Iodine',
      'Selenium',
      'Molybdenum',
      'Chromium'
    ];

    for (var nutrient in nutrients) {
      controllers[nutrient] = TextEditingController(
        text: widget.item[nutrient]?.toString() ?? '0',
      );
    }
  }

  Future<void> fetchUserDetails() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('jwt_token');

      if (token == null) {
        showError('로그인이 필요합니다.');
        return;
      }

      final response = await http.get(
        Uri.parse('http://10.10.10.150:5000/get-user-details'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> userDetails = jsonDecode(response.body);
        setState(() {
          gender = userDetails['gender'];
          DateTime birthday = DateTime.parse(userDetails['birthday']);
          age = DateTime.now().year - birthday.year;
        });

        fetchEvaluationResults();
      } else {
        showError('사용자 정보를 가져오는 중 오류가 발생했습니다.');
      }
    } catch (e) {
      showError('사용자 정보 조회 중 오류가 발생했습니다: $e');
    }
  }

  Future<void> fetchEvaluationResults() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('jwt_token');

      if (token == null) {
        showError('로그인이 필요합니다.');
        return;
      }

      final response = await http.get(
        Uri.parse('http://10.10.10.150:5000/get_tonic_sum_detail'),
        headers: {'Authorization': 'Bearer $token'},
      );

      print('응답 상태 코드: ${response.statusCode}');
      print('응답 본문: ${response.body}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final totals = body['evaluation'];

        if (totals != null && totals is Map<String, dynamic>) {
          setState(() {
            evaluationResults = totals;
          });
        } else {
          showError('올바른 형식의 데이터가 아닙니다.');
        }
      } else {
        showError('총합 정보를 가져오는 중 오류가 발생했습니다.');
      }
    } catch (e) {
      showError('응답 파싱 중 오류가 발생했습니다: $e');
    }
  }

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('영양 성분 수정 및 평가', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: evaluationResults.length,
                itemBuilder: (context, index) {
                  final entry = evaluationResults.entries.elementAt(index);
                  final evaluation = entry.value;

                  Color statusColor = evaluation['status'] == '부족'
                      ? Colors.blue
                      : evaluation['status'] == '과다'
                          ? Colors.red
                          : Colors.green;

                  return ListTile(
                    title: Text(
                      entry.key,
                      style: TextStyle(color: statusColor),
                    ),
                    subtitle: Text(
                      '섭취량: ${evaluation['intake']} mg\n'
                      '권장량: ${evaluation['recommended']} mg\n'
                      '상한 섭취량: ${evaluation['upper_limit']} mg\n'
                      '상태: ${evaluation['status']}',
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: fetchEvaluationResults,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: EdgeInsets.symmetric(vertical: 16.0),
              ),
              child: Text(
                '평가 갱신',
                style: TextStyle(fontSize: 18.0, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    controllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }
}
