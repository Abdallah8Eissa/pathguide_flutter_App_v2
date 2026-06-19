import '../models/career_plan_model.dart';

abstract class CareerPlannerState {}

class CareerPlannerInitial extends CareerPlannerState {}

class CareerPlannerLoading extends CareerPlannerState {}

class CareerPlannerLoaded extends CareerPlannerState {
  final CareerPlan plan;
  CareerPlannerLoaded(this.plan);
}

class CareerPlannerError extends CareerPlannerState {
  final String message;
  CareerPlannerError(this.message);
}
