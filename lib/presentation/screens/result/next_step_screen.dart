import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../diagnosis/body_map_screen.dart';

/// [NextStepScreen]
/// AI 분석 결과에 따른 후속 가이드(진료과, 권장 시점 등)를 보여주고,
/// 결과를 저장하거나 새로운 분석을 시작할 수 있는 화면입니다.
class NextStepScreen extends StatelessWidget {
  const NextStepScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('상세 & 다음 단계'),
          backgroundColor: Colors.transparent,
          elevation: 0
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // 긴급도 확인 요약 박스
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Color(0x264CAF50), // 연한 녹색 배경
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('긴급도 : 낮음', style: TextStyle(color: Colors.green, fontSize: 16, fontWeight: FontWeight.bold)),
                          SizedBox(height: 6),
                          Text('현재 증상은 즉각적인 응급 처치가 필요한 수준이 아닙니다.', style: TextStyle(color: Colors.grey, fontSize: 14)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // 후속 가이드 정보 항목들
                    _buildGuideRow(Icons.access_time, '병원 방문 권장 시점', '1주일 이상 지속 시'),
                    const SizedBox(height: 12),
                    _buildGuideRow(Icons.local_hospital_outlined, '추천 진료과', '신경과 / 내과'),
                  ],
                ),
              ),
            ),

            // [기능: 결과 저장] 메인 버튼
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1976D2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  // 저장 완료 피드백 후 홈 화면(첫 번째 라우트)으로 이동
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('결과가 내역에 안전하게 저장되었습니다.')),
                  );
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text('결과 저장', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),

            const SizedBox(height: 8),

            // [기능: 분석 초기화] 다시 분석하기 버튼
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.grey[700]!),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  // BodyMapScreen으로 이동하되, 기존 내비게이션 스택을 정리
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const BodyMapScreen()),
                        (route) => route.isFirst,
                  );
                },
                child: const Text('다시 분석하기', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// [메소드] 가이드 정보 행 빌더
  /// 가이드 아이콘과 타이틀, 상세 내용을 보여주는 공통 위젯입니다.
  Widget _buildGuideRow(IconData icon, String title, String content) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Row(
        children: [
          Icon(icon, color: Colors.grey, size: 28),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(content, style: const TextStyle(fontSize: 13, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }
}