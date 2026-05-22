/// 원인 분석 항목 모델
class CauseModel {
  final int rank;
  final String name;
  final String description;
  final List<String> tips;

  const CauseModel({
    required this.rank,
    required this.name,
    required this.description,
    required this.tips,
  });

  /// JSON 객체에서 CauseModel 인스턴스 생성
  factory CauseModel.fromJson(Map<String, dynamic> json) {
    return CauseModel(
      rank: json['rank'] as int,
      name: json['name'] as String,
      description: json['description'] as String,
      tips: (json['tips'] as List<dynamic>).map((e) => e.toString()).toList(),
    );
  }
}

/// 전체 분석 결과 모델
class AnalysisResultModel {
  final List<CauseModel> causes;
  final String department;
  final String urgency;
  final String summary;

  const AnalysisResultModel({
    required this.causes,
    required this.department,
    required this.urgency,
    required this.summary,
  });

  /// JSON 객체에서 AnalysisResultModel 및 중첩 CauseModel 리스트 생성
  factory AnalysisResultModel.fromJson(Map<String, dynamic> json) {
    return AnalysisResultModel(
      causes: (json['causes'] as List<dynamic>)
          .map((e) => CauseModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      department: json['department'] as String,
      urgency: json['urgency'] as String,
      summary: json['summary'] as String,
    );
  }
}