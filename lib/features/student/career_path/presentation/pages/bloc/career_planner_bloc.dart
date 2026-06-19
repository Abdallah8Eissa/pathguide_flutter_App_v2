import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pathguide_app/core/services/career_planner_api_service.dart';
import 'package:pathguide_app/core/services/saved_career_plan_api_service.dart';
import 'package:pathguide_app/core/services/student_api_service.dart';
import 'package:pathguide_app/features/auth/presentation/bloc/auth_bloc.dart';
import '../models/career_plan_model.dart';
import 'career_planner_event.dart';
import 'career_planner_state.dart';

class CareerPlannerBloc extends Bloc<CareerPlannerEvent, CareerPlannerState> {
  final AuthBloc authBloc;

  CareerPlannerBloc({required this.authBloc}) : super(CareerPlannerInitial()) {
    on<LoadActivePlan>(_onLoad);
    on<GenerateCareerPlan>(_onGenerate);
    on<MarkCourseCompleted>(_onMarkComplete);
  }

  Future<void> _refreshProfile() async {
    try {
      final currentState = authBloc.state;
      if (currentState is AuthAuthenticated) {
        final updatedUser =
            await StudentApiService.getProfile(currentState.user);
        authBloc.add(UserUpdateRequested(updatedUser));
      }
    } catch (_) {}
  }

  Future<void> _onLoad(
      LoadActivePlan event, Emitter<CareerPlannerState> emit) async {
    emit(CareerPlannerLoading());
    try {
      final data = await SavedCareerPlanApiService.getActivePlan();
      if (data == null) {
        emit(CareerPlannerInitial());
      } else {
        emit(CareerPlannerLoaded(CareerPlan.fromBackendJson(data)));
      }
    } catch (_) {
      emit(CareerPlannerInitial());
    }
  }

  Future<void> _onGenerate(
      GenerateCareerPlan event, Emitter<CareerPlannerState> emit) async {
    emit(CareerPlannerLoading());
    try {
      final pythonResult = await CareerPlannerApiService.createPlan(
        targetRole: event.targetRole,
        currentSkills: event.currentSkills,
      );
      final plan = CareerPlan.fromPythonJson(pythonResult);

      CareerPlan finalPlan = plan;
      try {
        final savedData =
            await SavedCareerPlanApiService.savePlan(plan.toSaveJson());
        finalPlan = CareerPlan.fromBackendJson(savedData);
      } catch (_) {}

      emit(CareerPlannerLoaded(finalPlan));

      try {
        final careerPathId =
            await StudentApiService.findCareerPathId(event.targetRole);
        if (careerPathId != null) {
          await StudentApiService.updateCareerPathById(careerPathId);
          await _refreshProfile();
        }
      } catch (_) {}
    } catch (e) {
      emit(CareerPlannerError(e.toString()));
    }
  }

  Future<void> _onMarkComplete(
      MarkCourseCompleted event, Emitter<CareerPlannerState> emit) async {
    final current = state;
    if (current is! CareerPlannerLoaded) return;

    final updatedCourses = current.plan.courses.map((c) {
      if (c.courseId == event.courseId) {
        return CareerCourse(
          courseId: c.courseId,
          step: c.step,
          title: c.title,
          skill: c.skill,
          duration: c.duration,
          rawHours: c.rawHours,
          cumulativeHours: c.cumulativeHours,
          url: c.url,
          prerequisites: c.prerequisites,
          isCompleted: true,
          certificateUrl: event.certificateUrl,
          rating: event.rating,
          review: event.review,
        );
      }
      return c;
    }).toList();

    emit(CareerPlannerLoaded(current.plan.copyWithCourses(updatedCourses)));

    if (current.plan.savedPlanId != null) {
      try {
        await SavedCareerPlanApiService.markCourseComplete(
          current.plan.savedPlanId!,
          event.courseId,
          certificateUrl: event.certificateUrl,
        );
      } catch (_) {}
    }

    try {
      final skillId = await StudentApiService.findSkillId(event.skillName);
      if (skillId != null) {
        try {
          await StudentApiService.addSkillById(skillId);
        } on DioException catch (e) {
          if (e.response?.statusCode != 400) rethrow;
        }
        await _refreshProfile();
      }
    } catch (_) {}
  }
}
