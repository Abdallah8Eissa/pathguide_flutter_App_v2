import 'package:pathguide_app/core/data/models.dart';
import 'package:pathguide_app/core/services/api_client.dart';

class InternshipReviewApiService {
  static final _dio = ApiClient.instance;

  /// Check if student already reviewed a specific application
  static Future<({bool exists, int? reviewId})> checkReviewExists(
      int applicationId) async {
    final response = await _dio.get('/internshipreviews/check/$applicationId');
    final data = response.data as Map<String, dynamic>;
    return (
      exists: (data['exists'] as bool?) ?? false,
      reviewId: data['reviewId'] as int?,
    );
  }

  /// Student creates a new review for a completed internship
  static Future<void> createReview({
    required int applicationId,
    required int overallRating, // 1–5
    String? reviewText,
  }) async {
    await _dio.post('/internshipreviews', data: {
      'applicationId': applicationId,
      'overallRating': overallRating,
      if (reviewText != null && reviewText.isNotEmpty) 'reviewText': reviewText,
    });
  }

  /// Student updates an existing review
  static Future<void> updateReview({
    required int reviewId,
    required int overallRating,
    String? reviewText,
  }) async {
    await _dio.put('/internshipreviews/$reviewId', data: {
      'overallRating': overallRating,
      if (reviewText != null && reviewText.isNotEmpty) 'reviewText': reviewText,
    });
  }

  /// Get all reviews submitted by the current student
  static Future<List<InternshipReviewModel>> getMyReviews() async {
    final response = await _dio.get('/internshipreviews/my');
    final list = response.data as List<dynamic>;
    return list
        .map((j) => InternshipReviewModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  /// Delete a review
  static Future<void> deleteReview(int reviewId) async {
    await _dio.delete('/internshipreviews/$reviewId');
  }
}
