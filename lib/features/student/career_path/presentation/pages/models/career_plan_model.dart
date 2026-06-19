class CareerCourse {
  final int? courseId;
  final int step;
  final String title;
  final String skill;
  final String duration;
  final double? rawHours;
  final double? cumulativeHours;
  final String? url;
  final List<String> prerequisites;
  bool isCompleted;
  String? certificateUrl;
  double? rating;
  String? review;

  CareerCourse({
    this.courseId,
    required this.step,
    required this.title,
    required this.skill,
    required this.duration,
    this.rawHours,
    this.cumulativeHours,
    this.url,
    this.prerequisites = const [],
    this.isCompleted = false,
    this.certificateUrl,
    this.rating,
    this.review,
  });

  // من Python AI (snake_case)
  factory CareerCourse.fromPythonJson(Map<String, dynamic> json) {
    final hours = json['hours'];
    return CareerCourse(
      step: json['step'] ?? 0,
      title: json['course_title'] ?? '',
      skill: json['skill'] ?? '',
      duration: hours != null ? '$hours hrs' : '',
      rawHours: (hours as num?)?.toDouble(),
      cumulativeHours: (json['cumulative_hours'] as num?)?.toDouble(),
      url: json['course_link'],
      prerequisites: List<String>.from(json['prerequisites'] ?? []),
    );
  }

  // من Backend (camelCase)
  factory CareerCourse.fromBackendJson(Map<String, dynamic> json) {
    final hours = json['hours'];
    return CareerCourse(
      courseId: json['courseId'],
      step: json['stepNumber'] ?? 0,
      title: json['courseTitle'] ?? '',
      skill: json['skillName'] ?? '',
      duration: hours != null ? '$hours hrs' : '',
      rawHours: (hours as num?)?.toDouble(),
      cumulativeHours: (json['cumulativeHours'] as num?)?.toDouble(),
      url: json['courseLink'],
      prerequisites: List<String>.from(json['prerequisites'] ?? []),
      isCompleted: json['isCompleted'] ?? false,
      certificateUrl: json['certificateUrl'],
    );
  }

  // للـ Save Request
  Map<String, dynamic> toSaveJson() => {
        'step': step,
        'skill': skill,
        'courseTitle': title,
        'courseLink': url ?? '',
        'hours': rawHours,
        'cumulativeHours': cumulativeHours,
        'prerequisites': prerequisites,
      };
}

class CareerPlan {
  final int? savedPlanId;
  final String targetRole;
  final List<String> skillsNeeded;
  final List<CareerCourse> courses;
  final String totalHours;
  final String weeksAt10H;
  final double? rawTotalHours;
  final double? rawWeeksAt10H;

  CareerPlan({
    this.savedPlanId,
    required this.targetRole,
    required this.skillsNeeded,
    required this.courses,
    required this.totalHours,
    required this.weeksAt10H,
    this.rawTotalHours,
    this.rawWeeksAt10H,
  });

  // من Python AI
  factory CareerPlan.fromPythonJson(Map<String, dynamic> json) {
    final stepsRaw = json['steps'] ?? [];
    final courses = (stepsRaw as List<dynamic>)
        .map((s) => CareerCourse.fromPythonJson(s as Map<String, dynamic>))
        .toList();
    return CareerPlan(
      targetRole: json['target_role'] ?? '',
      skillsNeeded: List<String>.from(json['skills_needed'] ?? []),
      courses: courses,
      totalHours: json['total_hours']?.toString() ?? '—',
      weeksAt10H: json['weeks_at_10h']?.toString() ?? '—',
      rawTotalHours: (json['total_hours'] as num?)?.toDouble(),
      rawWeeksAt10H: (json['weeks_at_10h'] as num?)?.toDouble(),
    );
  }

  // من Backend
  factory CareerPlan.fromBackendJson(Map<String, dynamic> json) {
    final coursesRaw = json['courses'] ?? [];
    final courses = (coursesRaw as List<dynamic>)
        .map((c) => CareerCourse.fromBackendJson(c as Map<String, dynamic>))
        .toList();
    final skills = json['skills'] as List<dynamic>?;
    return CareerPlan(
      savedPlanId: json['savedPlanId'],
      targetRole: json['targetRole'] ?? '',
      skillsNeeded: skills
              ?.map((s) => s['skillName']?.toString() ?? '')
              .where((s) => s.isNotEmpty)
              .toList() ??
          [],
      courses: courses,
      totalHours: json['totalHours']?.toString() ?? '—',
      weeksAt10H: json['weeksAt10H']?.toString() ?? '—',
      rawTotalHours: (json['totalHours'] as num?)?.toDouble(),
      rawWeeksAt10H: (json['weeksAt10H'] as num?)?.toDouble(),
    );
  }

  // للـ Save Request
  Map<String, dynamic> toSaveJson() => {
        'targetRole': targetRole,
        'skillsNeeded': skillsNeeded,
        'steps': courses.map((c) => c.toSaveJson()).toList(),
        'totalHours': rawTotalHours ?? 0,
        'weeksAt10H': rawWeeksAt10H ?? 0,
      };

  CareerPlan copyWithCourses(List<CareerCourse> newCourses) => CareerPlan(
        savedPlanId: savedPlanId,
        targetRole: targetRole,
        skillsNeeded: skillsNeeded,
        courses: newCourses,
        totalHours: totalHours,
        weeksAt10H: weeksAt10H,
        rawTotalHours: rawTotalHours,
        rawWeeksAt10H: rawWeeksAt10H,
      );
}
