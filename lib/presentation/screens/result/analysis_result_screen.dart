import 'package:flutter/material.dart';
import 'package:mp/core/theme/app_theme.dart';
import 'package:mp/data/models/analysis_result_model.dart';
import 'package:mp/presentation/widgets/custom_alert_box.dart';
import 'package:mp/presentation/screens/result/next_step_screen.dart';

/// AI 분석 결과 상세 화면
class AnalysisResultScreen extends StatelessWidget {
  final AnalysisResultModel result;

  const AnalysisResultScreen({super.key, required this.result});

  Color _urgencyColor(String urgency) {
    switch (urgency) {
      case '높음': return Colors.redAccent;
      case '보통': return Colors.orangeAccent;
      default: return Colors.greenAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI 분석 결과'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: const [
          Icon(Icons.check_circle, color: Colors.green),
          SizedBox(width: 24),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// 분석 요약 카드
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: AppTheme.cardDecoration,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('분석 요약',
                              style: TextStyle(fontSize: 12, color: Color(0xFF4FC3F7), fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(result.summary,
                              style: const TextStyle(fontSize: 15, color: Colors.white, height: 1.5)),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _infoChip(Icons.local_hospital_outlined, result.department, const Color(0xFF1976D2)),
                              const SizedBox(width: 8),
                              _infoChip(Icons.warning_amber_outlined, '긴급도: ${result.urgency}', _urgencyColor(result.urgency)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    /// 추정 원인 리스트
                    ...result.causes.asMap().entries.map((entry) {
                      final cause = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildResultCard(
                          '추정 원인 ${entry.key + 1}',
                          cause.name,
                          cause.description,
                          cause.tips,
                        ),
                      );
                    }),

                    const CustomAlertBox(
                      message: '이 결과는 의료 진단이 아닙니다. 증상 지속 시 전문의 상담을 권장합니다.',
                    ),
                  ],
                ),
              ),
            ),

            /// 하단 버튼
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1976D2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NextStepScreen()),
                ),
                child: const Text('다음 단계 보기',
                    style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildResultCard(String tag, String title, String desc, List<String> bullets) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: const BoxDecoration(
              color: Color(0x331976D2),
              borderRadius: BorderRadius.all(Radius.circular(4)),
            ),
            child: Text(tag,
                style: const TextStyle(fontSize: 11, color: Color(0xFF4FC3F7), fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 6),
          Text(desc, style: const TextStyle(fontSize: 14, color: Colors.grey, height: 1.4)),
          if (bullets.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...bullets.map((b) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 5),
                    child: Icon(Icons.fiber_manual_record, size: 6, color: Color(0xFF1976D2)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(b, style: const TextStyle(fontSize: 13, color: Colors.white))),
                ],
              ),
            )),
          ],
        ],
      ),
    );
  }
}