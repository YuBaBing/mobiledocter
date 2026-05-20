import 'package:flutter/material.dart';
import 'package:mp/core/theme/app_theme.dart';
import 'package:mp/data/models/symptom_model.dart';
import 'package:mp/presentation/widgets/custom_alert_box.dart';
import 'package:mp/presentation/screens/result/loading_analysis_screen.dart';

class SymptomConfirmScreen extends StatelessWidget {
  final List<SymptomModel> symptoms;
  const SymptomConfirmScreen({super.key, required this.symptoms});

  @override
  Widget build(BuildContext context) {
    List<SymptomModel> completeList = List.from(symptoms);

    return Scaffold(
      appBar: AppBar(
        title: const Text('입력 확인'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('최종 제출 전 검토',
                    style: TextStyle(fontSize: 16, color: Colors.grey)),
                Text('${completeList.length}개 부위',
                    style: const TextStyle(color: Color(0xFF1976D2))),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: completeList.length,
                itemBuilder: (context, index) {
                  final item = completeList[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: AppTheme.cardDecoration,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.part,
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1976D2))),
                        const SizedBox(height: 6),
                        Text(item.desc,
                            style: const TextStyle(fontSize: 14)),
                        const SizedBox(height: 6),
                        Text(item.detail,
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[500])),
                      ],
                    ),
                  );
                },
              ),
            ),
            const CustomAlertBox(
              message: 'AI 분석은 참고용입니다. 진단이 아닙니다.',
              icon: Icons.gavel_outlined,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1976D2),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LoadingAnalysisScreen(
                        symptoms: completeList, // ✅ symptoms 전달
                      ),
                    ),
                  );
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('분석 시작 ',
                        style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold)),
                    Icon(Icons.arrow_forward, color: Colors.white),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.grey[700]!),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.pop(context),
                child:
                const Text('부위 추가', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}