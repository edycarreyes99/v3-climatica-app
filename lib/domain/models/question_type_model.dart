class QuestionTypeModel {
  final int questionTypeId;
  final String name;

  QuestionTypeModel({
    required this.questionTypeId,
    required this.name,
  });

  factory QuestionTypeModel.fromJson(Map<String, dynamic> json) {
    return QuestionTypeModel(
      questionTypeId: json['questionTypeId'] ?? 0,
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'questionTypeId': questionTypeId,
      'name': name,
    };
  }
}
