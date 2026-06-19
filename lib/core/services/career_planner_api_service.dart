import 'package:pathguide_app/core/services/api_client.dart';

class CareerPlannerApiService {
  static final _dio = ApiClient.instance;

  static Future<List<String>> getRoles() async {
    final response = await _dio.get('/career-planner/roles');
    final list = response.data as List<dynamic>;
    return list.map((r) => r['name']?.toString() ?? r.toString()).toList();
  }

  static Future<List<String>> getSkills() async {
    final response = await _dio.get('/career-planner/skills');
    final list = response.data as List<dynamic>;
    return list.map((s) => s['name']?.toString() ?? s.toString()).toList();
  }

  static Future<Map<String, dynamic>> createPlan({
    required String targetRole,
    required List<String> currentSkills,
  }) async {
    final response = await _dio.post('/career-planner/plan', data: {
      'target_role': targetRole,
      'current_skills': currentSkills,
    });
    return response.data as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> getRecommendations({
    required List<String> currentSkills,
  }) async {
    final response = await _dio.post('/career-planner/recommend', data: {
      'current_skills': currentSkills,
    });
    return response.data as Map<String, dynamic>;
  }
}
