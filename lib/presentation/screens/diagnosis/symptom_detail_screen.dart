import 'package:flutter/material.dart';
import 'package:mp/data/models/symptom_model.dart';
import 'symptom_confirm_screen.dart';

class SymptomDetailScreen extends StatefulWidget {
  final String bodyPart;
  const SymptomDetailScreen({super.key, required this.bodyPart});

  @override
  State<SymptomDetailScreen> createState() => _SymptomDetailScreenState();
}

class _SymptomDetailScreenState extends State<SymptomDetailScreen> {
  int intensity = 3;
  String duration = '2-3일';
  final TextEditingController _descController = TextEditingController(
    text: '두통이 심하고, 특히 오전엔 눈 뒤쪽이 욱신거립니다. 빛에 민감하고...',
  );

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('증상 서술'), backgroundColor: Colors.transparent, elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('증상을 구체적으로 설명해주세요', style: TextStyle(fontSize: 16, color: Colors.grey)),
                        Chip(label: Text(widget.bodyPart), backgroundColor: const Color(0xFF1976D2)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text('통증 강도', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(5, (index) {
                        int currentBlock = index + 1;
                        bool isFilled = currentBlock <= intensity;
                        return GestureDetector(
                          onTap: () => setState(() => intensity = currentBlock),
                          child: Container(
                            width: MediaQuery.of(context).size.width * 0.15,
                            height: 24,
                            decoration: BoxDecoration(
                              color: isFilled ? const Color(0xFF1976D2) : const Color(0xFF2C2C2C),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        );
                      }),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('미약', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                          Text('심각', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text('지속 기간', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: ['1일 미만', '2-3일', '1주+'].map((time) {
                        bool isSelected = duration == time;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(time),
                            selected: isSelected,
                            selectedColor: const Color(0xFF1976D2),
                            onSelected: (val) => setState(() => duration = time),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    const Text('상세 증상 설명', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _descController,
                      maxLines: 5,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFF2C2C2C),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1976D2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SymptomConfirmScreen(
                        symptoms: [
                          SymptomModel(
                            part: widget.bodyPart,
                            desc: _descController.text,
                            detail: '강도: $intensity / 기간: $duration',
                          ),
                        ],
                      ),
                    ),
                  );
                },
                child: const Text('AI 분석 요청', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}