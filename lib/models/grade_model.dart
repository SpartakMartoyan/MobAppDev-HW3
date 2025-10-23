class GradeModel {
  double participation;
  double presentation;
  double midterm1;
  double midterm2;
  double finalProject;
  List<double> homeworks;

  GradeModel({
    required this.participation,
    required this.presentation,
    required this.midterm1,
    required this.midterm2,
    required this.finalProject,
    required this.homeworks,
  });

  factory GradeModel.defaults() {
    return GradeModel(
      participation: 100,
      presentation: 100,
      midterm1: 100,
      midterm2: 100,
      finalProject: 100,
      homeworks: [100, 100, 100, 100],
    );
  }

  void copyFrom(GradeModel other) {
    participation = other.participation;
    presentation = other.presentation;
    midterm1 = other.midterm1;
    midterm2 = other.midterm2;
    finalProject = other.finalProject;
    homeworks = List.from(other.homeworks);
  }

  static double clampGrade(double value) {
    if (value < 0) return 0;
    if (value > 100) return 100;
    return value;
  }

  double calculateFinalGrade() {
    final homeworkAvg = homeworks.isEmpty
        ? 0
        : homeworks.reduce((a, b) => a + b) / homeworks.length;

    return (participation * 0.10) +
        (presentation * 0.10) +
        (midterm1 * 0.10) +
        (midterm2 * 0.20) +
        (finalProject * 0.30) +
        (homeworkAvg * 0.20);
  }

  Map<String, dynamic> toJson() => {
    'participation': participation,
    'presentation': presentation,
    'midterm1': midterm1,
    'midterm2': midterm2,
    'finalProject': finalProject,
    'homeworks': homeworks,
  };

  factory GradeModel.fromJson(Map<String, dynamic> json) {
    final hw = (json['homeworks'] as List?)
        ?.map((e) => (e as num).toDouble())
        .toList() ??
        [100, 100, 100, 100];

    return GradeModel(
      participation: (json['participation'] ?? 100).toDouble(),
      presentation: (json['presentation'] ?? 100).toDouble(),
      midterm1: (json['midterm1'] ?? 100).toDouble(),
      midterm2: (json['midterm2'] ?? 100).toDouble(),
      finalProject: (json['finalProject'] ?? 100).toDouble(),
      homeworks: hw,
    );
  }
}