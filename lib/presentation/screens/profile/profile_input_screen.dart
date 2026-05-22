import 'package:flutter/material.dart';
import '../../widgets/custom_alert_box.dart';
import '../diagnosis/body_map_screen.dart';

/// 사용자 프로필 기본 정보 입력 화면
class ProfileInputScreen extends StatefulWidget {
  const ProfileInputScreen({super.key});

  @override
  State<ProfileInputScreen> createState() => _ProfileInputScreenState();
}

class _ProfileInputScreenState extends State<ProfileInputScreen> {
  String gender = '남성';
  final TextEditingController _ageController = TextEditingController(text: '35세');
  final TextEditingController _diseaseController = TextEditingController();

  @override
  void dispose() {
    _ageController.dispose();
    _diseaseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('기본 정보'),
        actions: [
          Center(
              child: Padding(
                  padding: const EdgeInsets.only(right: 24),
                  child: Text('1/2', style: TextStyle(color: Colors.grey[500]))))
        ],
        backgroundColor: Colors.transparent,
        elevation: 0,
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
                    /// 나이 입력
                    const Text('나이', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _ageController,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFF2C2C2C),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 24),

                    /// 성별 선택
                    const Text('성별', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: gender == '남성' ? const Color(0xFF1976D2) : const Color(0xFF2C2C2C),
                                side: BorderSide.none,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () => setState(() => gender = '남성'),
                              child: Text('남성', style: TextStyle(color: Colors.white, fontWeight: gender == '남성' ? FontWeight.bold : FontWeight.normal)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: gender == '여성' ? const Color(0xFF1976D2) : const Color(0xFF2C2C2C),
                                side: BorderSide.none,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () => setState(() => gender = '여성'),
                              child: Text('여성', style: TextStyle(color: Colors.white, fontWeight: gender == '여성' ? FontWeight.bold : FontWeight.normal)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    /// 기저질환 입력
                    const Text('기저질환 (선택)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _diseaseController,
                      decoration: InputDecoration(
                        hintText: '없음 / 직접 입력...',
                        filled: true,
                        fillColor: const Color(0xFF2C2C2C),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 32),
                    const CustomAlertBox(message: '정확한 정보 입력 시 더 나은 분석이 가능합니다.'),
                  ],
                ),
              ),
            ),

            /// 하단 이동 버튼
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1976D2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const BodyMapScreen()));
                },
                child: const Text('다음',
                    style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}