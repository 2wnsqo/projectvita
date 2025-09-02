import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // HTTP 요청을 위해 사용
import 'dart:convert'; // JSON 파싱을 위해 사용

class NutritionStatusPage extends StatelessWidget {
  final Map<String, dynamic> nutritionTotals;

  NutritionStatusPage({required this.nutritionTotals});

  final nutrientOrder = [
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '나의 영양 상태',
          style: TextStyle(
              color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: ListView.builder(
          itemCount: nutrientOrder.length,
          itemBuilder: (context, index) {
            final nutrient = nutrientOrder[index];
            final entry = nutritionTotals[nutrient];
            final intake = entry?['intake']?.toString() ?? 'N/A';
            final status = entry?['status'] ?? 'N/A';
            final color = _getStatusColor(status);

            return GestureDetector(
              onTap: () {
                _navigateToNutrientDetail(context, nutrient, status);
              },
              child: _buildNutrientCard(nutrient, intake, status, color),
            );
          },
        ),
      ),
    );
  }

  void _navigateToNutrientDetail(
      BuildContext context, String nutrient, String status) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            NutrientDetailPage(nutrient: nutrient, status: status),
      ),
    );
  }

  Widget _buildNutrientCard(
      String nutrient, String intake, String status, Color color) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      shadowColor: Colors.greenAccent.withOpacity(0.2),
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(Icons.circle, color: color, size: 14),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nutrient,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '섭취량: $intake',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  Text(
                    '상태: $status',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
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
        return Colors.grey;
    }
  }
}

class NutrientDetailPage extends StatefulWidget {
  final String nutrient;
  final String status;

  NutrientDetailPage({required this.nutrient, required this.status});

  @override
  _NutrientDetailPageState createState() => _NutrientDetailPageState();
}

class _NutrientDetailPageState extends State<NutrientDetailPage> {
  String fileContent = '';

  @override
  void initState() {
    super.initState();
    _fetchTextFromServer();
  }

  Future<void> _fetchTextFromServer() async {
    try {
      final response = await http.get(
        Uri.parse(
            'http://10.10.10.150:5000/get_text/${widget.status}/${widget.nutrient}'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          fileContent = data['content'];
        });
      } else {
        setState(() {
          fileContent = '파일을 불러올 수 없습니다.';
        });
      }
    } catch (e) {
      setState(() {
        fileContent = '오류가 발생했습니다: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.nutrient} 상세 정보',
          style: TextStyle(
              color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${widget.nutrient} 정보',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 12),
              Text(
                '${widget.nutrient} ${widget.status} 섭취중 입니다.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.normal),
              ),
              Divider(color: Colors.green, thickness: 1.2),
              SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    fileContent,
                    style: TextStyle(fontSize: 16, height: 1.4),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
