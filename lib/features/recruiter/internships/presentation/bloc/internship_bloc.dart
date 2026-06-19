import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pathguide_app/core/data/models.dart';
import 'package:pathguide_app/core/services/internship_api_service.dart';

part 'internship_event.dart';
part 'internship_state.dart';

class InternshipBloc extends Bloc<InternshipEvent, InternshipState> {
  InternshipBloc() : super(InternshipInitial()) {
    on<LoadMyInternships>((event, emit) async {
      emit(InternshipLoading());
      try {
        final internships = await InternshipApiService.getMyInternships();
        emit(InternshipLoaded(internships));
      } catch (e) {
        emit(InternshipError(e.toString()));
      }
    });

    on<LoadAllInternships>((event, emit) async {
      emit(InternshipLoading());
      try {
        final internships = await InternshipApiService.getInternships();
        emit(InternshipLoaded(internships));
      } catch (e) {
        emit(InternshipError(e.toString()));
      }
    });

    on<AddInternship>((event, emit) async {
      try {
        int? skillId;
        final skillName =
            event.internship.requiredSkill.split(',').first.trim();
        if (skillName.isNotEmpty) {
          skillId = await InternshipApiService.findSkillId(skillName);
        }

        await InternshipApiService.createInternship(
          title: event.internship.title,
          description: event.internship.description,
          location: event.internship.location,
          periodInWeeks: _parseWeeks(event.internship.duration),
          startDate: _toIso(event.internship.startDate),
          deadline: _toIso(event.internship.deadline),
          stipend: _parseStipend(event.internship.stipend),
          skillId: skillId,
        );
        add(LoadMyInternships());
      } catch (e) {
        emit(InternshipError(e.toString()));
      }
    });

    on<WithdrawInternship>((event, emit) async {
      try {
        await InternshipApiService.deleteInternship(event.internshipId);
        add(LoadMyInternships());
      } catch (e) {
        emit(InternshipError(e.toString()));
      }
    });
  }

  static String _toIso(String ddmmyyyy) {
    try {
      final p = ddmmyyyy.split('/');
      return '${p[2]}-${p[1].padLeft(2, '0')}-${p[0].padLeft(2, '0')}';
    } catch (_) {
      return ddmmyyyy;
    }
  }

  static int _parseWeeks(String duration) {
    final match = RegExp(r'\d+').firstMatch(duration);
    return match != null ? int.parse(match.group(0)!) : 12;
  }

  static double? _parseStipend(String stipend) {
    final match = RegExp(r'[\d.]+').firstMatch(stipend);
    return match != null ? double.tryParse(match.group(0)!) : null;
  }
}
