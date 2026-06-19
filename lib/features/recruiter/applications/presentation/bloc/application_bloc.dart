import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pathguide_app/core/services/application_api_service.dart';
import 'application_event.dart';
import 'application_state.dart';

class ApplicationBloc extends Bloc<ApplicationEvent, ApplicationState> {
  ApplicationBloc() : super(ApplicationInitial()) {
    on<LoadApplications>((event, emit) async {
      emit(ApplicationLoading());
      try {
        final applications =
            await ApplicationApiService.getRecruiterApplications();
        emit(ApplicationLoaded(applications: applications));
      } catch (e) {
        emit(ApplicationError(e.toString()));
      }
    });

    on<UpdateApplicationStatus>((event, emit) async {
      try {
        await ApplicationApiService.updateStatus(
          event.applicationId,
          event.status,
          reviewerNotes: event.feedback,
          performanceRating: event.rating?.toInt(),
        );
        add(LoadApplications());
      } catch (e) {
        emit(ApplicationError(e.toString()));
      }
    });
  }
}
