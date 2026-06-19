import 'package:flutter/material.dart';
import 'package:pathguide_app/core/data/models.dart';
import 'package:pathguide_app/core/services/application_api_service.dart';
import 'package:pathguide_app/core/theme/app_colors.dart';
import 'package:pathguide_app/core/widgets/reusable_widgets.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pathguide_app/features/student/applications/presentation/bloc/student_application_bloc.dart';
import 'package:pathguide_app/features/student/applications/presentation/bloc/student_application_event.dart';

class InternshipDetailScreen extends StatelessWidget {
  final InternshipModel internship;
  const InternshipDetailScreen({super.key, required this.internship});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail'),
        actions: [
          IconButton(icon: const Icon(Icons.share_outlined), onPressed: () {}),
          IconButton(icon: const Icon(Icons.bookmark_border), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.business,
                        color: AppColors.primaryBlue, size: 40),
                  ),
                  const SizedBox(height: 16),
                  Text(internship.title,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  Text('${internship.company} • ${internship.location}',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('Job Description'),
            const SizedBox(height: 12),
            Text(internship.description,
                style: const TextStyle(
                    color: AppColors.textSecondary, height: 1.6)),
            const SizedBox(height: 24),
            _buildSectionTitle('Details'),
            const SizedBox(height: 12),
            _buildRequirementItem('Duration: ${internship.duration}'),
            _buildRequirementItem('Stipend: ${internship.stipend}'),
            _buildRequirementItem('Start Date: ${internship.startDate}'),
            _buildRequirementItem('Deadline: ${internship.deadline}'),
            _buildRequirementItem(
                'Required Skill: ${internship.requiredSkill}'),
            const SizedBox(height: 32),
            GradientButton(
              text: 'Apply Now',
              onPressed: () => _applyNow(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _applyNow(BuildContext context) async {
    try {
      await ApplicationApiService.apply(int.parse(internship.id));
      if (!context.mounted) return;
      context.read<StudentApplicationBloc>().add(LoadStudentApplications());

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle,
                  color: AppColors.success, size: 60),
              const SizedBox(height: 16),
              const Text('Application Sent!',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('${internship.company} will review your profile soon.',
                  textAlign: TextAlign.center),
              const SizedBox(height: 24),
              GradientButton(
                text: 'Back to Jobs',
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      );
    } on DioException catch (e) {
      if (!context.mounted) return;
      String message = 'Failed to apply. Please try again.';
      if (e.response?.data is Map) {
        message = e.response!.data['message']?.toString() ?? message;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: AppColors.dangerRed),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('An error occurred. Please try again.'),
            backgroundColor: AppColors.dangerRed),
      );
    }
  }

  Widget _buildSectionTitle(String title) => Text(title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold));

  Widget _buildRequirementItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline,
              color: AppColors.primaryBlue, size: 20),
          const SizedBox(width: 12),
          Expanded(
              child: Text(text,
                  style: const TextStyle(color: AppColors.textSecondary))),
        ],
      ),
    );
  }
}
