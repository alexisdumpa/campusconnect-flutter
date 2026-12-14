class ScheduleData {
  final Map<String, dynamic> student;
  final List<DaySchedule> weeklySchedule;
  final Map<String, dynamic> summary;

  const ScheduleData({
    required this.student,
    required this.weeklySchedule,
    required this.summary,
  });

  factory ScheduleData.fromJson(Map<String, dynamic> json) {
    final studentData =
        json["student"] as Map<String, dynamic>? ?? {"name": "Student"};
    final scheduleList = (json["weekly_schedule"] as List?) ?? [];

    // Print exactly what Laravel sent so we can see it in the console
    print("LARAVEL SUMMARY DATA: ${json["summary"]}");

    final summaryData = json["summary"] as Map<String, dynamic>? ??
        {
          "total_subjects": 0,
          "total_units": 0,
          "school_year": "N/A",
          "semester": "N/A"
        };

    return ScheduleData(
      student: studentData,
      weeklySchedule: scheduleList
          .map((d) => DaySchedule.fromJson(d as Map<String, dynamic>))
          .toList(),
      summary: summaryData,
    );
  }
}

class DaySchedule {
  final String day;
  final List<Map<String, dynamic>> classes;

  const DaySchedule({required this.day, required this.classes});

  factory DaySchedule.fromJson(Map<String, dynamic> json) => DaySchedule(
        day: json["day"] as String? ?? "Unknown",
        classes: (json["classes"] as List?)?.cast<Map<String, dynamic>>() ?? [],
      );
}
