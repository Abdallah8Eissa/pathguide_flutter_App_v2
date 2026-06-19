import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pathguide_app/core/services/application_api_service.dart';
import 'package:pathguide_app/core/services/internship_review_api_service.dart';
import 'student_application_event.dart';
import 'student_application_state.dart';

class StudentApplicationBloc
    extends Bloc<StudentApplicationEvent, StudentApplicationState> {
  StudentApplicationBloc() : super(StudentApplicationInitial()) {
    on<LoadStudentApplications>((event, emit) async {
      emit(StudentApplicationLoading());
      try {
        final applications = await ApplicationApiService.getMyApplications();

        Set<int> reviewedIds = {};
        try {
          final myReviews = await InternshipReviewApiService.getMyReviews();
          reviewedIds = myReviews.map((r) => r.applicationId).toSet();
        } catch (_) {}

        emit(StudentApplicationLoaded(
          applications: applications,
          reviewedApplicationIds: reviewedIds,
        ));
      } catch (e) {
        emit(StudentApplicationError(e.toString()));
      }
    });

    on<SubmitStudentReview>((event, emit) async {
      final currentState = state;
      try {
        final applicationId = int.parse(event.applicationId);

        final check =
            await InternshipReviewApiService.checkReviewExists(applicationId);

        if (check.exists && check.reviewId != null) {
          await InternshipReviewApiService.updateReview(
            reviewId: check.reviewId!,
            overallRating: event.rating.toInt(),
            reviewText: event.review,
          );
        } else {
          await InternshipReviewApiService.createReview(
            applicationId: applicationId,
            overallRating: event.rating.toInt(),
            reviewText: event.review,
          );
        }

        add(LoadStudentApplications());
      } catch (e) {
        emit(StudentApplicationError(e.toString()));
        if (currentState is StudentApplicationLoaded) {
          emit(currentState);
        }
      }
    });
  }
}
