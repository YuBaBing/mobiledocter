
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mp/data/models/symptom_model.dart';
import 'package:mp/data/models/analysis_result_model.dart';
import 'package:mp/presentation/screens/result/analysis_result_screen.dart';
import '../../../secrets.dart';

/// [LoadingAnalysisScreen]
/// 증상 데이터를 바탕으로 AI 분석을 수행하고, 결과를 기다리는 동안 로딩 화면을 보여줍니다.
class LoadingAnalysisScreen extends StatefulWidget {
  final List<SymptomModel> symptoms;
  const LoadingAnalysisScreen({super.key, required this.symptoms});

  @override
  State<LoadingAnalysisScreen> createState() => _LoadingAnalysisScreenState();
}

class _LoadingAnalysisScreenState extends State<LoadingAnalysisScreen>
    with SingleTickerProviderStateMixin {
  /// 로딩 회전 애니메이션 제어
  late AnimationController _controller;
  late Animation<double> _rotateAnim;

  /// 화면에 표시될 현재 진행 상태 메시지
  String _statusText = 'AI가 증상을 분석하고 있습니다...';

  /// API 키를 안전하게 관리 (secrets.dart 사용)
  static const String _apiKey = geminiApiKey;

  @override
  void initState() {
    super.initState();
    // 애니메이션 컨트롤러 초기화 및 반복 설정
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _rotateAnim = Tween<double>(begin: 0, end: 1).animate(_controller);

    // 분석 프로세스 시작
    _startAnalysis();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// [메소드] 프롬프트 생성
  /// 사용자가 입력한 SymptomModel 리스트를 JSON 형식으로 분석하도록 AI에게 보낼 텍스트를 구성합니다.
  String _buildPrompt() {
    final buffer = StringBuffer();
    buffer.writeln('다음은 사용자가 입력한 증상 정보입니다. 아래 JSON 형식으로만 응답하세요. 다른 텍스트는 절대 포함하지 마세요.\n');

    buffer.writeln('=== 증상 정보 ===');
    for (final s in widget.symptoms) {
      buffer.writeln('- 부위: ${s.part}');
      buffer.writeln('  설명: ${s.desc}');
      buffer.writeln('  세부: ${s.detail}');
    }

    buffer.writeln('\n=== 응답 형식 (JSON만 반환) ===');
    buffer.writeln('''
{
  "causes": [
    {
      "rank": 1,
      "name": "질환명",
      "description": "이 질환에 대한 설명 (2~3문장)",
      "tips": ["관리 팁 1", "관리 팁 2", "관리 팁 3"]
    },
    {
      "rank": 2,
      "name": "질환명",
      "description": "이 질환에 대한 설명 (2~3문장)",
      "tips": []
    }
  ],
  "department": "추천 진료과",
  "urgency": "낮음 또는 보통 또는 높음",
  "summary": "전체 증상에 대한 한 줄 요약"
}''');

    buffer.writeln('\n주의: 이것은 의료 진단이 아닌 정보 제공 목적입니다. 반드시 JSON만 반환하세요.');
    return buffer.toString();
  }

  /// [메소드] Gemini API 호출
  /// HTTP POST 요청을 보내고 응답받은 JSON 문자열을 AnalysisResultModel로 변환합니다.
  Future<AnalysisResultModel> _callGeminiApi() async {
    final prompt = _buildPrompt();

    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$_apiKey',
    );

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {"text": prompt}
            ]
          }
        ]
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('API 호출 실패: ${response.statusCode}\n${response.body}');
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    final rawText = data['candidates'][0]['content']['parts'][0]['text'] as String;

    // AI 응답의 마크다운 포맷(```json 등) 제거
    final cleaned = rawText
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    final json = jsonDecode(cleaned);
    return AnalysisResultModel.fromJson(json);
  }

  /// [메소드] 분석 로직 실행
  /// 사용자에게 단계를 보여주며 API 통신을 수행하고, 성공 시 결과 화면으로 이동합니다.
  Future<void> _startAnalysis() async {
    try {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      setState(() => _statusText = '증상 패턴을 파악하고 있습니다...');

      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      setState(() => _statusText = '관련 질환을 검토하고 있습니다...');

      // 실제 API 통신
      final result = await _callGeminiApi();

      if (!mounted) return;
      setState(() => _statusText = '분석 완료!');
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;
      // 분석 결과 페이지로 화면 전환
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AnalysisResultScreen(result: result),
        ),
      );
    } catch (e) {
      // 분석 실패 시 오류 다이얼로그 노출
      if (!mounted) return;
      _showErrorDialog(e.toString());
    }
  }

  /// [메소드] 오류 다이얼로그 표시
  /// 분석 실패 시 사용자에게 알리고 돌아가거나 재시도할 수 있는 옵션을 제공합니다.
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E2130),
        title: const Text('분석 실패', style: TextStyle(color: Colors.white)),
        content: Text(
          'AI 분석 중 문제가 발생했습니다.\n잠시 후 다시 시도해주세요.\n\n$message',
          style: const TextStyle(color: Colors.grey, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // 다이얼로그 닫기
              Navigator.pop(context); // 이전 화면으로 돌아가기
            },
            child: const Text('돌아가기', style: TextStyle(color: Color(0xFF1976D2))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // 다이얼로그 닫기
              _startAnalysis(); // 분석 재시도
            },
            child: const Text('재시도', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111318),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 로딩 아이콘 애니메이션
            AnimatedBuilder(
              animation: _rotateAnim,
              builder: (_, child) => Transform.rotate(
                angle: _rotateAnim.value * 6.28318,
                child: child,
              ),
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const SweepGradient(
                    colors: [Color(0xFF1976D2), Color(0xFF111318)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1976D2).withOpacity(0.4),
                      blurRadius: 24,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: CircleAvatar(
                    backgroundColor: Color(0xFF111318),
                    child: Icon(Icons.psychology, color: Color(0xFF1976D2), size: 32),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              'AI 분석 중',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            // 분석 상태 메시지 애니메이션
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: Text(
                _statusText,
                key: ValueKey(_statusText),
                style: const TextStyle(color: Color(0xFF8A93A8), fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 48),
            // 분석 중인 증상 정보 표시
            ...widget.symptoms.map((s) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.circle, size: 6, color: Color(0xFF1976D2)),
                  const SizedBox(width: 8),
                  Text(
                    '${s.part}  —  ${s.desc}',
                    style: const TextStyle(color: Color(0xFF5A6478), fontSize: 13),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}