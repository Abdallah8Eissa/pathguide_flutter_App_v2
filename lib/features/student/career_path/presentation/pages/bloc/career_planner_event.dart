abstract class CareerPlannerEvent {}

class LoadActivePlan extends CareerPlannerEvent {}

class GenerateCareerPlan extends CareerPlannerEvent {
  final String targetRole;
  final List<String> currentSkills;
  GenerateCareerPlan({required this.targetRole, required this.currentSkills});
}

class MarkCourseCompleted extends CareerPlannerEvent {
  final int courseId;
  final String skillName; // ← جديد
  final String? certificateUrl;
  final double? rating;
  final String? review;

  MarkCourseCompleted({
    required this.courseId,
    required this.skillName, // ← جديد
    this.certificateUrl,
    this.rating,
    this.review,
  });
}
