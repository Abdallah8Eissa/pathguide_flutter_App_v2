import 'package:dio/dio.dart';
import 'package:pathguide_app/core/services/api_client.dart';

class SavedCareerPlanApiService {
  static final _dio = ApiClient.instance;

  // GET /api/savedcareerplans/active
  static Future<Map<String, dynamic>?> getActivePlan() async {
    try {
      final response = await _dio.get('/savedcareerplans/active');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  // POST /api/savedcareerplans
  static Future<Map<String, dynamic>> savePlan(
      Map<String, dynamic> data) async {
    final response = await _dio.post('/savedcareerplans', data: data);
    return response.data as Map<String, dynamic>;
  }

  // PUT /api/savedcareerplans/{planId}/courses/{courseId}/complete
  static Future<void> markCourseComplete(
    int planId,
    int courseId, {
    String? certificateUrl,
  }) async {
    await _dio.put(
      '/savedcareerplans/$planId/courses/$courseId/complete',
      data: {'certificateUrl': certificateUrl},
    );
  }
}
