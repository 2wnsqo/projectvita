import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../screens/screen_index.dart';

class TapPlusPlus extends StatelessWidget {
  final String extractedText;

  TapPlusPlus({required this.extractedText});

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _dosageController = TextEditingController();

  Future<int> _getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('jwt_token');

    if (token == null) {
      throw Exception('JWT 토큰이 없습니다');
    }

    final response = await http.get(
      Uri.parse('http://10.10.10.150:5000/user'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['user_id'] as int;
    } else {
      throw Exception('사용자 정보를 가져오는 데 실패했습니다: ${response.body}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vitamins = _extractVitamins(extractedText);

    return Scaffold(
      appBar: AppBar(
        title: Text('추출된 문자 보기'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildTextField(_titleController, '제목을 입력하세요', Icons.title),
            SizedBox(height: 20),
            _buildTextField(
              _dosageController,
              '복용 횟수를 입력하세요',
              Icons.medical_services,
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 20),
            _buildVitaminTable(vitamins),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                try {
                  int userId = await _getUserId();
                  final response = await _saveToDatabase(
                    userId: userId,
                    title: _titleController.text,
                    dosage: _dosageController.text,
                    vitamins: vitamins,
                  );

                  if (response.statusCode == 201) {
                    _showDialog(context, '성공', '영양정보가 저장되었습니다.', true);
                  } else {
                    final responseBody = jsonDecode(response.body);
                    final errorMessage =
                        responseBody['message'] ?? '서버 오류가 발생했습니다.';
                    _showDialog(context, '오류', errorMessage, false);
                  }
                } catch (e) {
                  _showDialog(context, '오류', '데이터 저장 중 오류가 발생했습니다: $e', false);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
              ),
              child: Text('영양정보 저장하기', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
      ),
      keyboardType: keyboardType,
    );
  }

  Widget _buildVitaminTable(Map<String, double> vitamins) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      margin: EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: DataTable(
          columns: [
            DataColumn(
              label: Text('영양소', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            DataColumn(
              label:
                  Text('양 (mg)', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
          rows: vitamins.entries.map((entry) {
            return DataRow(
              cells: [
                DataCell(Text(entry.key)),
                DataCell(Text('${entry.value} mg')),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Map<String, double> _extractVitamins(String text) {
    return {
      'VitaminA': double.tryParse(_extractVitaminInfo(text, '비타민A')) ?? 0.0,
      'VitaminD': double.tryParse(_extractVitaminInfo(text, '비타민D')) ?? 0.0,
      'VitaminE': double.tryParse(_extractVitaminInfo(text, '비타민E')) ?? 0.0,
      'VitaminK': double.tryParse(_extractVitaminInfo(text, '비타민K')) ?? 0.0,
      'VitaminC': double.tryParse(_extractVitaminInfo(text, '비타민C')) ?? 0.0,
      'Thiamine': double.tryParse(_extractVitaminInfo(text, '비타민B1')) ?? 0.0,
      'Riboflavin': double.tryParse(_extractVitaminInfo(text, '비타민B2')) ?? 0.0,
      'Niacin': double.tryParse(_extractVitaminInfo(text, '니아신')) ?? 0.0,
      'VitaminB6': double.tryParse(_extractVitaminInfo(text, '비타민B6')) ?? 0.0,
      'FolicAcid': double.tryParse(_extractVitaminInfo(text, '엽산')) ?? 0.0,
      'VitaminB12': double.tryParse(_extractVitaminInfo(text, '비타민B12')) ?? 0.0,
      'PantothenicAcid':
          double.tryParse(_extractVitaminInfo(text, '판토텐산')) ?? 0.0,
      'Biotin': double.tryParse(_extractVitaminInfo(text, '비오틴')) ?? 0.0,
      'Calcium': double.tryParse(_extractVitaminInfo(text, '칼슘')) ?? 0.0,
      'Phosphorus': double.tryParse(_extractVitaminInfo(text, '인')) ?? 0.0,
      'Sodium': double.tryParse(_extractVitaminInfo(text, '나트륨')) ?? 0.0,
      'Chlorine': double.tryParse(_extractVitaminInfo(text, '염소')) ?? 0.0,
      'Potassium': double.tryParse(_extractVitaminInfo(text, '칼륨')) ?? 0.0,
      'Magnesium': double.tryParse(_extractVitaminInfo(text, '마그네슘')) ?? 0.0,
      'Iron': double.tryParse(_extractVitaminInfo(text, '철')) ?? 0.0,
      'Zinc': double.tryParse(_extractVitaminInfo(text, '아연')) ?? 0.0,
      'Copper': double.tryParse(_extractVitaminInfo(text, '구리')) ?? 0.0,
      'Fluorine': double.tryParse(_extractVitaminInfo(text, '플루오린')) ?? 0.0,
      'Manganese': double.tryParse(_extractVitaminInfo(text, '망간')) ?? 0.0,
      'Iodine': double.tryParse(_extractVitaminInfo(text, '요오드')) ?? 0.0,
      'Selenium': double.tryParse(_extractVitaminInfo(text, '셀레늄')) ?? 0.0,
      'Molybdenum': double.tryParse(_extractVitaminInfo(text, '몰리브덴')) ?? 0.0,
      'Chromium': double.tryParse(_extractVitaminInfo(text, '크롬')) ?? 0.0,
    };
  }

  String _extractVitaminInfo(String text, String vitaminName) {
    final regex = RegExp(
      '${RegExp.escape(vitaminName)}\\s+([0-9]+(?:\\.[0-9]+)?)',
      caseSensitive: false,
    );
    final match = regex.firstMatch(text);
    return match != null ? match.group(1) ?? '0' : '0';
  }

  Future<http.Response> _saveToDatabase({
    required int userId,
    required String title,
    required String dosage,
    required Map<String, double> vitamins,
  }) async {
    return await http.post(
      Uri.parse('http://10.10.10.150:5000/save-tonic-detail'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'title': title,
        'dosage': dosage,
        ...vitamins.map((key, value) => MapEntry(key, value.toString())),
      }),
    );
  }

  void _showDialog(
      BuildContext context, String title, String content, bool isSuccess) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              if (isSuccess) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => IndexScreen(userId: ''),
                  ),
                );
              }
            },
            child: Text('확인'),
          ),
        ],
      ),
    );
  }
}
