import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'nutrition_detail_page.dart';
import 'good.dart'; // 상태 페이지 임포트
import 'package:shared_preferences/shared_preferences.dart';

class TabHome extends StatefulWidget {
  @override
  _TabHomeState createState() => _TabHomeState();
}

class _TabHomeState extends State<TabHome> {
  List<dynamic> _nutritionData = [];
  Map<String, dynamic> _nutritionTotals = {};

  final List<String> nutrientOrder = [
    "VitaminA",
    "VitaminD",
    "VitaminE",
    "VitaminK",
    "VitaminC",
    "Thiamine",
    "Riboflavin",
    "Niacin",
    "VitaminB6",
    "FolicAcid",
    "VitaminB12",
    "PantothenicAcid",
    "Biotin",
    "Calcium",
    "Phosphorus",
    "Sodium",
    "Chlorine",
    "Potassium",
    "Magnesium",
    "Iron",
    "Zinc",
    "Copper",
    "Fluorine",
    "Manganese",
    "Iodine",
    "Selenium",
    "Molybdenum",
    "Chromium"
  ];

  @override
  void initState() {
    super.initState();
    fetchNutritionInfo();
    fetchNutritionTotals();
  }

  Future<void> fetchNutritionInfo() async {
    try {
      final token = await _getToken();
      if (token == null) return;

      final response = await http.get(
        Uri.parse('http://10.10.10.150:5000/get-tonic-detail'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        setState(() {
          _nutritionData = jsonDecode(response.body) ?? [];
        });
      } else {
        print('영양 정보 로드 실패: ${response.body}');
      }
    } catch (error) {
      print('영양 정보 가져오기 에러: $error');
    }
  }

  Future<void> fetchNutritionTotals() async {
    try {
      final token = await _getToken();
      if (token == null) return;

      final response = await http.get(
        Uri.parse('http://10.10.10.150:5000/get_tonic_sum_detail'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body != null && body['evaluation'] != null) {
          setState(() {
            _nutritionTotals = Map<String, dynamic>.from(body['evaluation']);
          });
        } else {
          setState(() {
            _nutritionTotals = {};
          });
        }
      } else {
        print('총 영양 정보 로드 실패: ${response.body}');
      }
    } catch (error) {
      print('총 영양 정보 가져오기 에러: $error');
    }
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '영양정보',
          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 1,
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildNutritionTotalsCard(),
                SizedBox(height: 16),
                _nutritionData.isEmpty
                    ? Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        physics: NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: _nutritionData.length,
                        itemBuilder: (context, index) {
                          final item = _nutritionData[index];
                          return _buildNutritionCard(item);
                        },
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _refreshData() async {
    await fetchNutritionInfo();
    await fetchNutritionTotals();
  }

  Widget _buildNutritionCard(Map<String, dynamic> item) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      elevation: 4,
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        title: Text(
          item['title'],
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '복용 횟수: ${item['dosage']}',
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit, color: Colors.green),
              onPressed: () => _showEditDialog(item),
            ),
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () => _confirmDelete(item['tonic_number']),
            ),
          ],
        ),
        onTap: () => _navigateToDetailPage(item),
      ),
    );
  }

  void _navigateToStatusPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NutritionStatusPage(
          nutritionTotals: _nutritionTotals,
        ),
      ),
    );
  }

  Widget _buildNutritionTotalsCard() {
    return GestureDetector(
      onTap: _navigateToStatusPage,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: nutrientOrder.length,
            itemBuilder: (context, index) {
              final nutrient = nutrientOrder[index];
              final entry = _nutritionTotals[nutrient];
              final intake = entry?['intake']?.toString() ?? 'N/A';
              final color = _getStatusColor(entry?['status'] ?? 'N/A');
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('$nutrient:', style: TextStyle(fontSize: 15)),
                  Text(intake, style: TextStyle(fontSize: 15, color: color)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case '부족':
        return Colors.blue;
      case '과다':
        return Colors.red;
      case '적정':
        return Colors.green;
      default:
        return Colors.black;
    }
  }

  void _showEditDialog(Map<String, dynamic> item) {
    final titleController = TextEditingController(text: item['title']);
    final dosageController =
        TextEditingController(text: item['dosage'].toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('정보 수정'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(labelText: '제목'),
              ),
              SizedBox(height: 8),
              TextField(
                controller: dosageController,
                decoration: InputDecoration(labelText: '복용 횟수'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('취소'),
            ),
            TextButton(
              onPressed: () async {
                await _updateNutritionItem(item['tonic_number'],
                    titleController.text, dosageController.text);
                Navigator.of(context).pop();
                await _refreshData();
              },
              child: Text(
                '저장',
                style: TextStyle(color: Colors.green),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _updateNutritionItem(
      int tonicNumber, String newTitle, String newDosage) async {
    final token = await _getToken();
    if (token == null) return;

    final response = await http.put(
      Uri.parse('http://10.10.10.150:5000/update-tonic-detail/$tonicNumber'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'title': newTitle, 'dosage': int.tryParse(newDosage)}),
    );

    if (response.statusCode != 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('업데이트 실패!'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _confirmDelete(int tonicNumber) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('삭제 확인'),
          content: Text('이 항목을 삭제하시겠습니까?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('취소'),
            ),
            TextButton(
              onPressed: () async {
                await _deleteNutritionItem(tonicNumber);
                Navigator.of(context).pop();
              },
              child: Text(
                '삭제',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteNutritionItem(int tonicNumber) async {
    final token = await _getToken();
    if (token == null) return;

    final response = await http.delete(
      Uri.parse('http://10.10.10.150:5000/delete-tonic-detail/$tonicNumber'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      await _refreshData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('삭제 성공!'), backgroundColor: Colors.green),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('삭제 실패!'), backgroundColor: Colors.red),
      );
    }
  }

  void _navigateToDetailPage(Map<String, dynamic> item) async {
    final updatedValues = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NutritionDetailPage(
          item: item,
          tonicNumber: item['tonic_number'],
        ),
      ),
    );

    if (updatedValues != null) {
      await _refreshData();
    }
  }
}
