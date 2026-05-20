import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mp/data/models/symptom_model.dart';
import 'package:mp/data/models/analysis_result_model.dart';
import 'package:mp/presentation/screens/result/analysis_result_screen.dart';

class LoadingAnalysisScreen extends StatefulWidget {
  final List<SymptomModel> symptoms;
  const LoadingAnalysisScreen({super.key, required this.symptoms});

  @override
  State<LoadingAnalysisScreen> createState() => _LoadingAnalysisScreenState();
}

class _LoadingAnalysisScreenState extends State<LoadingAnalysisScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotateAnim;
  String _statusText = 'AI가 증상을 분석하고 있습니다...';

  static const String _apiKey = 'AIzaSyChz20tV802uFs-l_WptGFm8SPexT88PhI';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _rotateAnim = Tween<double>(begin: 0, end: 1).animate(_controller);
    _startAnalysis();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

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
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw Exception('API 호출 실패: ${response.statusCode}\n${response.body}');
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    final rawText = data['candidates'][0]['content']['parts'][0]['text'] as String;

    final cleaned = rawText.replaceAll('```json', '').replaceAll('```', '').trim();
    final json = jsonDecode(cleaned);
    return AnalysisResultModel.fromJson(json);
  }

  Future<void> _startAnalysis() async {
    try {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      setState(() => _statusText = '증상 패턴을 파악하고 있습니다...');

      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      setState(() => _statusText = '관련 질환을 검토하고 있습니다...');

      final result = await _callGeminiApi();

      if (!mounted) return;
      setState(() => _statusText = '분석 완료!');
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AnalysisResultScreen(result: result),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _showErrorDialog(e.toString());
    }
  }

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
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('돌아가기', style: TextStyle(color: Color(0xFF1976D2))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _startAnalysis();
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