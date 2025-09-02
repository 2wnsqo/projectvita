import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class NutritionDetailPage extends StatefulWidget {
  final dynamic item;
  final int tonicNumber;

  NutritionDetailPage({required this.item, required this.tonicNumber});

  @override
  _NutritionDetailPageState createState() => _NutritionDetailPageState();
}

class _NutritionDetailPageState extends State<NutritionDetailPage> {
  final Map<String, TextEditingController> controllers = {};

  final List<String> nutrientOrder = [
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

  @override
  void initState() {
    super.initState();
    nutrientOrder.forEach((nutrient) {
      controllers[nutrient] = TextEditingController(
        text: widget.item[nutrient]?.toString() ?? '0',
      );
    });
  }

  Future<void> updateNutritionDetail() async {
    final updatedValues = {
      for (var entry in controllers.entries) entry.key: entry.value.text,
    };

    final response = await http.put(
      Uri.parse(
          'http://10.10.10.150:5000/update-tonic-detail/${widget.tonicNumber}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(updatedValues),
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('영양 성분이 성공적으로 업데이트되었습니다.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, updatedValues);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('업데이트 실패!'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '영양 성분 수정',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.green,
        iconTheme: IconThemeData(color: Colors.white),
        elevation: 2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: nutrientOrder.length,
                itemBuilder: (context, index) {
                  final nutrient = nutrientOrder[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: TextField(
                      controller: controllers[nutrient],
                      decoration: InputDecoration(
                        labelText: '$nutrient (mg)',
                        filled: true,
                        fillColor: Colors.grey[200],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                      ),
                      keyboardType:
                          TextInputType.numberWithOptions(decimal: true),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 16),
            Container(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: updateNutritionDetail,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 16.0),
                ),
                child: Text(
                  '저장하기',
                  style: TextStyle(
                    fontSize: 18.0,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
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
