import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../profile/profile_input_screen.dart';

/// [TermsScreen]
/// 앱의 필수 이용 약관 고지 화면입니다. 사용자의 동의를 얻은 후 다음 단계로 이동합니다.
class TermsScreen extends StatefulWidget {
  const TermsScreen({super.key});

  @override
  State<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends State<TermsScreen> {
  /// 이용 약관 동의 상태 관리 변수
  bool isChecked = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('이용 약관'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // 약관 본문 영역
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const Icon(Icons.gavel, size: 40, color: Color(0xFF1976D2)),
                    const SizedBox(height: 20),
                    _buildTermsBox('⚠️ 의료적 면책 고지', '이 앱은 의료 진단 도구가 아닙니다. AI의 분석 결과는 단순 참고용이며, 전문적인 의료인의 의견을 대체하지 않습니다.'),
                    const SizedBox(height: 16),
                    _buildTermsBox('🤖 AI 정확도 안내', 'AI 분석은 입력된 증상을 기반으로 하며 오류 가능성이 있습니다. 심각한 증상 발생 시 즉시 병원을 방문하세요.'),
                    const SizedBox(height: 16),
                    _buildTermsBox('🔒 개인정보 처리', '입력하신 증상 및 기본 데이터는 암호화되어 처리되며, 분석 이외의 용도로 사용되지 않습니다.'),
                  ],
                ),
              ),
            ),

            // 동의 체크박스 영역
            Row(
              children: [
                Checkbox(
                  value: isChecked,
                  activeColor: const Color(0xFF1976D2),
                  onChanged: (val) => setState(() => isChecked = val ?? false),
                ),
                const Text('동의합니다', style: TextStyle(fontSize: 16)),
              ],
            ),
            const SizedBox(height: 16),

            // 다음 화면 이동 버튼 (상태에 따라 활성화/비활성화)
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isChecked ? const Color(0xFF1976D2) : Colors.grey[700],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: isChecked
                    ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileInputScreen()))
                    : null,
                child: const Text('동의 후 시작', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 약관 내용을 표시하는 공통 카드 위젯
  Widget _buildTermsBox(String title, String content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(content, style: const TextStyle(fontSize: 14, color: Colors.grey, height: 1.4)),
        ],
      ),
    );
  }
}