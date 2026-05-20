import 'package:flutter/material.dart';
import 'symptom_detail_screen.dart'; // diagnosis 폴더 같은 위치라 상대경로 그대로

// ─────────────────────────────────────────────
// 신체 부위 enum
// ─────────────────────────────────────────────
enum BodyPart {
  head('머리', '두통, 어지러움, 탈모 등'),
  neck('목', '목 통증, 경직, 인후통 등'),
  leftShoulder('왼쪽 어깨', '어깨 결림, 회전근개 손상 등'),
  rightShoulder('오른쪽 어깨', '어깨 결림, 회전근개 손상 등'),
  chest('가슴', '흉통, 호흡 곤란, 두근거림 등'),
  abdomen('복부', '복통, 소화불량, 팽만감 등'),
  leftArm('왼쪽 팔', '팔 통증, 저림, 근육통 등'),
  rightArm('오른쪽 팔', '팔 통증, 저림, 근육통 등'),
  leftHand('왼쪽 손', '손 통증, 저림, 손목 통증 등'),
  rightHand('오른쪽 손', '손 통증, 저림, 손목 통증 등'),
  pelvis('골반/허리', '요통, 골반통, 디스크 등'),
  leftThigh('왼쪽 허벅지', '허벅지 통증, 좌골신경통 등'),
  rightThigh('오른쪽 허벅지', '허벅지 통증, 좌골신경통 등'),
  leftKnee('왼쪽 무릎', '무릎 통증, 연골 손상 등'),
  rightKnee('오른쪽 무릎', '무릎 통증, 연골 손상 등'),
  leftLeg('왼쪽 종아리', '종아리 통증, 쥐, 정맥류 등'),
  rightLeg('오른쪽 종아리', '종아리 통증, 쥐, 정맥류 등'),
  leftFoot('왼쪽 발', '발 통증, 족저근막염, 발목 통증 등'),
  rightFoot('오른쪽 발', '발 통증, 족저근막염, 발목 통증 등');

  const BodyPart(this.label, this.hint);
  final String label;
  final String hint;
}

// ─────────────────────────────────────────────
// 메인 화면
// ─────────────────────────────────────────────
class BodyMapScreen extends StatefulWidget {
  const BodyMapScreen({super.key});

  @override
  State<BodyMapScreen> createState() => _BodyMapScreenState();
}

class _BodyMapScreenState extends State<BodyMapScreen>
    with SingleTickerProviderStateMixin {
  BodyPart? selectedPart;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  // ✅ 핵심 수정: SizedBox의 정확한 위치를 추적하는 GlobalKey
  final GlobalKey _bodyKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _onPartSelected(BodyPart part) {
    setState(() => selectedPart = part);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111318),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSubtitle(),
            Expanded(child: _buildBodyMap()),
            _buildBottomPanel(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF1E2130),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_back_ios_new,
                  color: Colors.white70, size: 16),
            ),
          ),
          const Expanded(
            child: Text(
              '신체 부위 선택',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF1E2130),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.info_outline, color: Colors.white70, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitle() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Text(
        '불편한 부위를 탭해 주세요',
        style: TextStyle(
          color: Color(0xFF8A93A8),
          fontSize: 14,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildBodyMap() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final modelHeight = constraints.maxHeight * 0.95;
        final modelWidth = modelHeight * 0.45;

        return Center(
          child: SizedBox(
            key: _bodyKey, // ✅ GlobalKey 부착
            width: modelWidth,
            height: modelHeight,
            child: AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, __) {
                return GestureDetector(
                  onTapUp: (details) {
                    // ✅ _bodyKey로 SizedBox의 RenderBox를 정확히 가져옴
                    final RenderBox? box =
                    _bodyKey.currentContext?.findRenderObject() as RenderBox?;
                    if (box == null) return;
                    final localPos = box.globalToLocal(details.globalPosition);
                    _handleTap(localPos, modelWidth, modelHeight);
                  },
                  child: CustomPaint(
                    size: Size(modelWidth, modelHeight),
                    painter: BodySilhouettePainter(
                      selectedPart: selectedPart,
                      pulseValue: selectedPart == null ? _pulseAnim.value : 1.0,
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _handleTap(Offset pos, double w, double h) {
    final hitBoxes = <BodyPart, Rect>{
      BodyPart.head:           Rect.fromLTWH(w * 0.28, h * 0.00, w * 0.44, h * 0.11),
      BodyPart.neck:           Rect.fromLTWH(w * 0.35, h * 0.11, w * 0.30, h * 0.05),
      BodyPart.leftShoulder:   Rect.fromLTWH(w * 0.00, h * 0.15, w * 0.28, h * 0.08),
      BodyPart.rightShoulder:  Rect.fromLTWH(w * 0.72, h * 0.15, w * 0.28, h * 0.08),
      BodyPart.chest:          Rect.fromLTWH(w * 0.25, h * 0.16, w * 0.50, h * 0.16),
      BodyPart.leftArm:        Rect.fromLTWH(w * 0.00, h * 0.23, w * 0.22, h * 0.20),
      BodyPart.rightArm:       Rect.fromLTWH(w * 0.78, h * 0.23, w * 0.22, h * 0.20),
      BodyPart.abdomen:        Rect.fromLTWH(w * 0.27, h * 0.32, w * 0.46, h * 0.13),
      BodyPart.leftHand:       Rect.fromLTWH(w * 0.00, h * 0.43, w * 0.20, h * 0.08),
      BodyPart.rightHand:      Rect.fromLTWH(w * 0.80, h * 0.43, w * 0.20, h * 0.08),
      BodyPart.pelvis:         Rect.fromLTWH(w * 0.24, h * 0.45, w * 0.52, h * 0.10),
      BodyPart.leftThigh:      Rect.fromLTWH(w * 0.24, h * 0.55, w * 0.22, h * 0.15),
      BodyPart.rightThigh:     Rect.fromLTWH(w * 0.54, h * 0.55, w * 0.22, h * 0.15),
      BodyPart.leftKnee:       Rect.fromLTWH(w * 0.24, h * 0.70, w * 0.22, h * 0.07),
      BodyPart.rightKnee:      Rect.fromLTWH(w * 0.54, h * 0.70, w * 0.22, h * 0.07),
      BodyPart.leftLeg:        Rect.fromLTWH(w * 0.25, h * 0.77, w * 0.20, h * 0.12),
      BodyPart.rightLeg:       Rect.fromLTWH(w * 0.55, h * 0.77, w * 0.20, h * 0.12),
      BodyPart.leftFoot:       Rect.fromLTWH(w * 0.22, h * 0.89, w * 0.24, h * 0.11),
      BodyPart.rightFoot:      Rect.fromLTWH(w * 0.54, h * 0.89, w * 0.24, h * 0.11),
    };

    for (final entry in hitBoxes.entries) {
      if (entry.value.contains(pos)) {
        _onPartSelected(entry.key);
        return;
      }
    }
  }

  Widget _buildBottomPanel() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: const BoxDecoration(
        color: Color(0xFF161A24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF2E3347),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          if (selectedPart == null) _buildEmptyState() else _buildSelectedInfo(),
          const SizedBox(height: 16),
          _buildNextButton(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFF1E2130),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.touch_app_outlined,
              color: Color(0xFF4A5568), size: 22),
        ),
        const SizedBox(width: 12),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '부위를 선택해 주세요',
              style: TextStyle(
                color: Color(0xFF8A93A8),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 2),
            Text(
              '인체 모형에서 불편한 곳을 탭하세요',
              style: TextStyle(color: Color(0xFF4A5568), fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSelectedInfo() {
    final part = selectedPart!;
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2563EB).withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(Icons.location_on, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                part.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                part.hint,
                style: const TextStyle(color: Color(0xFF8A93A8), fontSize: 11),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => setState(() => selectedPart = null),
          child: const Icon(Icons.close, color: Color(0xFF4A5568), size: 20),
        ),
      ],
    );
  }

  Widget _buildNextButton() {
    final isEnabled = selectedPart != null;
    return GestureDetector(
      onTap: isEnabled
          ? () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SymptomDetailScreen(
              bodyPart: selectedPart!.label,
            ),
          ),
        );
      }
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: isEnabled
              ? const LinearGradient(
            colors: [Color(0xFF2563EB), Color(0xFF1E40AF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : null,
          color: isEnabled ? null : const Color(0xFF1E2130),
          borderRadius: BorderRadius.circular(16),
          boxShadow: isEnabled
              ? [
            BoxShadow(
              color: const Color(0xFF2563EB).withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ]
              : [],
        ),
        child: Center(
          child: Text(
            isEnabled
                ? '${selectedPart!.label} 선택 완료  →'
                : '부위를 먼저 선택해주세요',
            style: TextStyle(
              color: isEnabled ? Colors.white : const Color(0xFF4A5568),
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// CustomPainter: 인체 실루엣
// ─────────────────────────────────────────────
class BodySilhouettePainter extends CustomPainter {
  final BodyPart? selectedPart;
  final double pulseValue;

  BodySilhouettePainter({
    required this.selectedPart,
    required this.pulseValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _drawSilhouette(canvas, w, h);
    if (selectedPart != null) {
      _drawHighlight(canvas, w, h, selectedPart!);
    }
    _drawPartDots(canvas, w, h);
  }

  void _drawSilhouette(Canvas canvas, double w, double h) {
    final fillPaint = Paint()
      ..color = const Color(0xFF1E2A3A)
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = const Color(0xFF2A4A6A).withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final parts = _buildBodyPaths(w, h);
    for (final path in parts.values) {
      canvas.drawPath(path, fillPaint);
      canvas.drawPath(path, strokePaint);
    }

    final headCenter = Offset(w * 0.5, h * 0.055);
    final headRadius = w * 0.22;
    canvas.drawCircle(headCenter, headRadius, fillPaint);
    canvas.drawCircle(headCenter, headRadius, strokePaint);
  }

  Map<BodyPart, Path> _buildBodyPaths(double w, double h) {
    return {
      BodyPart.neck: _roundedRect(
          Rect.fromLTWH(w * 0.38, h * 0.11, w * 0.24, h * 0.055), 6),
      BodyPart.leftShoulder: _trapezoid(
        Offset(w * 0.0, h * 0.155), Offset(w * 0.28, h * 0.155),
        Offset(w * 0.28, h * 0.22), Offset(w * 0.0, h * 0.20),
      ),
      BodyPart.rightShoulder: _trapezoid(
        Offset(w * 0.72, h * 0.155), Offset(w * 1.0, h * 0.155),
        Offset(w * 1.0, h * 0.20), Offset(w * 0.72, h * 0.22),
      ),
      BodyPart.chest: _roundedRect(
          Rect.fromLTWH(w * 0.25, h * 0.155, w * 0.50, h * 0.16), 10),
      BodyPart.abdomen: _roundedRect(
          Rect.fromLTWH(w * 0.27, h * 0.315, w * 0.46, h * 0.13), 8),
      BodyPart.leftArm: _roundedRect(
          Rect.fromLTWH(w * 0.02, h * 0.22, w * 0.18, h * 0.22), 8),
      BodyPart.rightArm: _roundedRect(
          Rect.fromLTWH(w * 0.80, h * 0.22, w * 0.18, h * 0.22), 8),
      BodyPart.leftHand: _roundedRect(
          Rect.fromLTWH(w * 0.02, h * 0.44, w * 0.17, h * 0.075), 8),
      BodyPart.rightHand: _roundedRect(
          Rect.fromLTWH(w * 0.81, h * 0.44, w * 0.17, h * 0.075), 8),
      BodyPart.pelvis: _roundedRect(
          Rect.fromLTWH(w * 0.23, h * 0.445, w * 0.54, h * 0.095), 8),
      BodyPart.leftThigh: _roundedRect(
          Rect.fromLTWH(w * 0.24, h * 0.54, w * 0.22, h * 0.16), 8),
      BodyPart.rightThigh: _roundedRect(
          Rect.fromLTWH(w * 0.54, h * 0.54, w * 0.22, h * 0.16), 8),
      BodyPart.leftKnee: _roundedRect(
          Rect.fromLTWH(w * 0.245, h * 0.70, w * 0.21, h * 0.065), 7),
      BodyPart.rightKnee: _roundedRect(
          Rect.fromLTWH(w * 0.545, h * 0.70, w * 0.21, h * 0.065), 7),
      BodyPart.leftLeg: _roundedRect(
          Rect.fromLTWH(w * 0.255, h * 0.765, w * 0.195, h * 0.125), 7),
      BodyPart.rightLeg: _roundedRect(
          Rect.fromLTWH(w * 0.55, h * 0.765, w * 0.195, h * 0.125), 7),
      BodyPart.leftFoot: _roundedRect(
          Rect.fromLTWH(w * 0.21, h * 0.89, w * 0.25, h * 0.095), 8),
      BodyPart.rightFoot: _roundedRect(
          Rect.fromLTWH(w * 0.54, h * 0.89, w * 0.25, h * 0.095), 8),
    };
  }

  void _drawHighlight(Canvas canvas, double w, double h, BodyPart part) {
    final glowPaint = Paint()
      ..color = const Color(0xFF3B82F6).withOpacity(0.25 * pulseValue)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);

    final fillPaint = Paint()
      ..color = const Color(0xFF2563EB).withOpacity(0.55)
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = const Color(0xFF60A5FA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    Path? path;
    if (part == BodyPart.head) {
      final headCenter = Offset(w * 0.5, h * 0.055);
      final headRadius = w * 0.22;
      path = Path()
        ..addOval(Rect.fromCircle(center: headCenter, radius: headRadius));
    } else {
      path = _buildBodyPaths(w, h)[part];
    }

    if (path != null) {
      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, fillPaint);
      canvas.drawPath(path, strokePaint);
    }
  }

  void _drawPartDots(Canvas canvas, double w, double h) {
    final dotCenters = <BodyPart, Offset>{
      BodyPart.head:           Offset(w * 0.5,   h * 0.055),
      BodyPart.neck:           Offset(w * 0.5,   h * 0.135),
      BodyPart.leftShoulder:   Offset(w * 0.14,  h * 0.177),
      BodyPart.rightShoulder:  Offset(w * 0.86,  h * 0.177),
      BodyPart.chest:          Offset(w * 0.5,   h * 0.235),
      BodyPart.abdomen:        Offset(w * 0.5,   h * 0.38),
      BodyPart.leftArm:        Offset(w * 0.11,  h * 0.33),
      BodyPart.rightArm:       Offset(w * 0.89,  h * 0.33),
      BodyPart.leftHand:       Offset(w * 0.105, h * 0.477),
      BodyPart.rightHand:      Offset(w * 0.895, h * 0.477),
      BodyPart.pelvis:         Offset(w * 0.5,   h * 0.49),
      BodyPart.leftThigh:      Offset(w * 0.35,  h * 0.62),
      BodyPart.rightThigh:     Offset(w * 0.65,  h * 0.62),
      BodyPart.leftKnee:       Offset(w * 0.35,  h * 0.733),
      BodyPart.rightKnee:      Offset(w * 0.65,  h * 0.733),
      BodyPart.leftLeg:        Offset(w * 0.352, h * 0.827),
      BodyPart.rightLeg:       Offset(w * 0.648, h * 0.827),
      BodyPart.leftFoot:       Offset(w * 0.335, h * 0.937),
      BodyPart.rightFoot:      Offset(w * 0.665, h * 0.937),
    };

    for (final entry in dotCenters.entries) {
      final isSelected = selectedPart == entry.key;
      final dotPaint = Paint()
        ..color = isSelected ? const Color(0xFF60A5FA) : const Color(0xFF3A4A60)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(entry.value, isSelected ? 4.5 : 3.0, dotPaint);

      if (isSelected) {
        final ringPaint = Paint()
          ..color = const Color(0xFF60A5FA).withOpacity(0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;
        canvas.drawCircle(entry.value, 7.5, ringPaint);
      }
    }
  }

  Path _roundedRect(Rect rect, double radius) {
    return Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
  }

  Path _trapezoid(Offset tl, Offset tr, Offset br, Offset bl) {
    return Path()
      ..moveTo(tl.dx, tl.dy)
      ..lineTo(tr.dx, tr.dy)
      ..lineTo(br.dx, br.dy)
      ..lineTo(bl.dx, bl.dy)
      ..close();
  }

  @override
  bool shouldRepaint(BodySilhouettePainter oldDelegate) =>
      oldDelegate.selectedPart != selectedPart ||
          oldDelegate.pulseValue != pulseValue;
}