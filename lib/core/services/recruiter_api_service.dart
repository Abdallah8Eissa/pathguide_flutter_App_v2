import 'package:pathguide_app/core/services/api_client.dart';

class RecruiterApiService {
  static final _dio = ApiClient.instance;

  static Future<Map<String, dynamic>> getProfile() async {
    final response = await _dio.get('/recruiters/profile');
    return response.data as Map<String, dynamic>;
  }

  static Future<void> updateProfile({
    String? companyName,
    String? companyDescription,
    String? website,
    String? logoUrl,
  }) async {
    await _dio.put('/recruiters/profile', data: {
      if (companyName != null) 'companyName': companyName,
      if (companyDescription != null) 'companyDescription': companyDescription,
      if (website != null) 'website': website,
      if (logoUrl != null) 'logoUrl': logoUrl,
    });
  }
}
