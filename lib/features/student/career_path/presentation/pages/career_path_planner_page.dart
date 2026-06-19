import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pathguide_app/core/theme/app_colors.dart';
import 'package:pathguide_app/core/widgets/reusable_widgets.dart';
import 'package:pathguide_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'bloc/career_planner_bloc.dart';
import 'bloc/career_planner_event.dart';
import 'bloc/career_planner_state.dart';
import 'models/career_plan_model.dart';
import 'package:url_launcher/url_launcher.dart';

class CareerPathPlannerPage extends StatelessWidget {
  const CareerPathPlannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CareerPlannerBloc(
        authBloc: context.read<AuthBloc>(),
      ),
      child: const _CareerPathPlannerView(),
    );
  }
}

class _CareerPathPlannerView extends StatefulWidget {
  const _CareerPathPlannerView();

  @override
  State<_CareerPathPlannerView> createState() => _CareerPathPlannerViewState();
}

class _CareerPathPlannerViewState extends State<_CareerPathPlannerView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CareerPlannerBloc>().add(LoadActivePlan());
    });
  }

  List<CareerCourse> get _courses {
    final s = context.read<CareerPlannerBloc>().state;
    return s is CareerPlannerLoaded ? s.plan.courses : [];
  }

  int get _completedCount => _courses.where((c) => c.isCompleted).length;
  double get _progress =>
      _courses.isEmpty ? 0 : _completedCount / _courses.length;

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final targetRole = user?.careerPath ?? 'Full-Stack Developer';
    final currentSkills =
        (user?.skills as List<dynamic>?)?.map((e) => e.toString()).toList() ??
            <String>['HTML5', 'CSS3', 'JavaScript'];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: AppColors.darkNavy, size: 20),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go('/student/dashboard'),
        ),
        title: const Text('Career Path Planner',
            style: TextStyle(
                color: AppColors.darkNavy,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
      ),
      bottomNavigationBar: const StudentBottomNav(currentIndex: 3),
      body: BlocBuilder<CareerPlannerBloc, CareerPlannerState>(
        builder: (context, state) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Your Roadmap',
                    subtitle:
                        'Generate and track your personalized learning path to your dream career.',
                  ),
                  const SizedBox(height: 32),
                  _buildCareerGoalCard(targetRole),
                  const SizedBox(height: 16),
                  _buildCurrentSkillsCard(currentSkills),
                  const SizedBox(height: 32),

                  // ── State-driven content ──────────────────────────
                  if (state is CareerPlannerInitial)
                    _buildGenerateButton(context, targetRole, currentSkills),

                  if (state is CareerPlannerLoading) _buildLoadingState(),

                  if (state is CareerPlannerError)
                    _buildErrorState(context, targetRole, currentSkills),

                  if (state is CareerPlannerLoaded) ...[
                    SectionHeader(
                      title: 'Path to $targetRole',
                      subtitle:
                          'A data-driven curriculum based on current industry requirements.',
                    ),
                    const SizedBox(height: 20),
                    _buildSummaryStats(state.plan),
                    const SizedBox(height: 32),
                    _buildRequiredSkillsSection(
                        state.plan.skillsNeeded, currentSkills),
                    const SizedBox(height: 24),
                    _buildSkillsToLearnSection(state.plan.skillsNeeded
                        .where((s) => !currentSkills
                            .map((c) => c.toLowerCase())
                            .contains(s.toLowerCase()))
                        .toList()),
                    const SizedBox(height: 32),
                    const SectionHeader(
                      title: 'Learning Journey',
                      subtitle:
                          'Follow these courses in order to build your skills progressively.',
                    ),
                    const SizedBox(height: 16),
                    _buildProgressBar(),
                    const SizedBox(height: 24),
                    ..._courses.asMap().entries.map((e) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _buildCourseItem(e.value, e.key),
                        )),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => context.read<CareerPlannerBloc>().add(
                            GenerateCareerPlan(
                              targetRole: targetRole,
                              currentSkills: currentSkills,
                            ),
                          ),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Regenerate Plan'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Generate Button ────────────────────────────────────────────────────────

  Widget _buildGenerateButton(
      BuildContext context, String targetRole, List<String> currentSkills) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryBlue, AppColors.teal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: AppColors.primaryBlue.withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 6))
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 40),
          const SizedBox(height: 16),
          const Text('Ready to build your path?',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            'Our AI will analyze your skills and generate a personalized learning roadmap.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.read<CareerPlannerBloc>().add(
                  GenerateCareerPlan(
                    targetRole: targetRole,
                    currentSkills: currentSkills,
                  ),
                ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryBlue,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('Generate My Plan',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
    );
  }

  // ── Loading ────────────────────────────────────────────────────────────────

  Widget _buildLoadingState() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          CircularProgressIndicator(color: AppColors.primaryBlue),
          SizedBox(height: 24),
          Text('Building your personalized roadmap...',
              style: TextStyle(color: AppColors.mutedText, fontSize: 14)),
          SizedBox(height: 8),
          Text('This may take a few seconds',
              style: TextStyle(color: AppColors.mutedText, fontSize: 12)),
        ],
      ),
    );
  }

  // ── Error ──────────────────────────────────────────────────────────────────

  Widget _buildErrorState(
      BuildContext context, String targetRole, List<String> currentSkills) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded,
              color: AppColors.mutedText, size: 48),
          const SizedBox(height: 16),
          const Text('Service Unavailable',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.darkNavy)),
          const SizedBox(height: 8),
          const Text(
            'The Career Planner AI is currently offline. Please try again later.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.mutedText, fontSize: 13),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => context.read<CareerPlannerBloc>().add(
                  GenerateCareerPlan(
                    targetRole: targetRole,
                    currentSkills: currentSkills,
                  ),
                ),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Try Again'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  // ── Progress Bar ───────────────────────────────────────────────────────────

  Widget _buildProgressBar() {
    final pct = (_progress * 100).toStringAsFixed(0);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Overall Progress',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppColors.darkNavy)),
                  const SizedBox(height: 2),
                  Text(
                      '$_completedCount of ${_courses.length} courses completed',
                      style: const TextStyle(
                          color: AppColors.mutedText, fontSize: 12)),
                ],
              ),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [AppColors.primaryBlue, AppColors.teal]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text('$pct%',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: _progress),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOut,
              builder: (_, value, __) => LinearProgressIndicator(
                value: value,
                minHeight: 10,
                backgroundColor: AppColors.background,
                valueColor: const AlwaysStoppedAnimation(AppColors.primaryBlue),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: _courses.asMap().entries.map((e) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    height: 4,
                    decoration: BoxDecoration(
                      color: e.value.isCompleted
                          ? AppColors.successGreen
                          : AppColors.cardBorder,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (_completedCount == _courses.length && _courses.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.successGreen.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.successGreen.withValues(alpha: 0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.emoji_events_rounded,
                      color: AppColors.successGreen, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                        'All courses completed! You\'re career-ready 🚀',
                        style: TextStyle(
                            color: AppColors.successGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 13)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Course Card ────────────────────────────────────────────────────────────

  Widget _buildCourseItem(CareerCourse course, int index) {
    final authState = context.read<AuthBloc>().state;
    final profileSkills = authState is AuthAuthenticated
        ? authState.user.skills.map((s) => s.toLowerCase()).toList()
        : <String>[];
    final effectivelyCompleted = course.isCompleted ||
        profileSkills.contains(course.skill.toLowerCase());

    final isCurrent = !effectivelyCompleted &&
        index ==
            _courses.indexWhere((c) {
              final skills = authState is AuthAuthenticated
                  ? authState.user.skills.map((s) => s.toLowerCase()).toList()
                  : <String>[];
              return !c.isCompleted && !skills.contains(c.skill.toLowerCase());
            });

    final color = effectivelyCompleted
        ? AppColors.successGreen
        : (isCurrent ? AppColors.primaryBlue : AppColors.cardBorder);

    return AppCard(
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 6,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    bottomLeft: Radius.circular(20)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (effectivelyCompleted)
                          const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: Icon(Icons.check_circle,
                                color: AppColors.successGreen, size: 18),
                          ),
                        Expanded(
                          child: Text(
                            course.title,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: effectivelyCompleted
                                  ? AppColors.mutedText
                                  : AppColors.darkNavy,
                              decoration: effectivelyCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        StatusBadge(
                            label: course.skill,
                            color: effectivelyCompleted
                                ? AppColors.mutedText
                                : AppColors.primaryBlue),
                        const SizedBox(width: 12),
                        const Icon(Icons.access_time,
                            size: 14, color: AppColors.mutedText),
                        const SizedBox(width: 4),
                        Text(course.duration,
                            style: const TextStyle(
                                color: AppColors.mutedText, fontSize: 12)),
                        const Spacer(),
                        if (isCurrent)
                          const StatusBadge(
                              label: 'In Progress',
                              color: AppColors.primaryBlue),
                      ],
                    ),
                    if (effectivelyCompleted && course.rating != null) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          RatingStars(rating: course.rating!, size: 13),
                          const SizedBox(width: 8),
                          if (course.review != null)
                            Expanded(
                              child: Text('"${course.review!}"',
                                  style: const TextStyle(
                                      color: AppColors.mutedText,
                                      fontSize: 11,
                                      fontStyle: FontStyle.italic),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: course.url != null
                                ? () => _launchUrl(course.url!)
                                : null,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 44),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text('View Details'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: effectivelyCompleted
                                ? null
                                : () => _showMarkCompleteDialog(course),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(0, 44),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              backgroundColor: effectivelyCompleted
                                  ? AppColors.successGreen
                                  : null,
                              disabledBackgroundColor: AppColors.successGreen,
                              disabledForegroundColor: Colors.white,
                            ),
                            child: Text(effectivelyCompleted
                                ? 'Completed'
                                : 'Complete'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Mark Complete Dialog ───────────────────────────────────────────────────
  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showMarkCompleteDialog(CareerCourse course) {
    final certController = TextEditingController();
    double selectedRating = 0;
    final reviewController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Complete Course',
              style: TextStyle(
                  color: AppColors.darkNavy,
                  fontWeight: FontWeight.bold,
                  fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.primaryBlue.withValues(alpha: 0.15)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.menu_book_rounded,
                          color: AppColors.primaryBlue, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(course.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: AppColors.darkNavy)),
                            const SizedBox(height: 2),
                            Text('${course.skill} · ${course.duration}',
                                style: const TextStyle(
                                    color: AppColors.mutedText, fontSize: 11)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AppTextField(
                  label: 'Certificate URL (optional)',
                  hint: 'https://coursera.org/verify/...',
                  controller: certController,
                  prefixIcon: Icons.verified_rounded,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Paste a link to your certificate from Coursera, Udemy, etc.',
                  style: TextStyle(fontSize: 10, color: AppColors.mutedText),
                ),
                const SizedBox(height: 20),
                const Text('Rate This Course',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: AppColors.darkNavy)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    final filled = i < selectedRating;
                    return GestureDetector(
                      onTap: () =>
                          setDialogState(() => selectedRating = i + 1.0),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          filled
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: filled
                              ? const Color(0xFFF59E0B)
                              : AppColors.mutedText,
                          size: 34,
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 20),
                AppTextField(
                  label: 'Your Review (optional)',
                  hint: 'Share what you learned...',
                  controller: reviewController,
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel',
                  style: TextStyle(color: AppColors.mutedText)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.read<CareerPlannerBloc>().add(MarkCourseCompleted(
                      courseId: course.courseId ?? 0,
                      skillName: course.skill, // ← ضيف السطر ده
                      certificateUrl: certController.text.trim().isEmpty
                          ? null
                          : certController.text.trim(),
                      rating: selectedRating == 0 ? null : selectedRating,
                      review: reviewController.text.trim().isEmpty
                          ? null
                          : reviewController.text.trim(),
                    ));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Course marked as complete! Progress saved.'),
                    backgroundColor: AppColors.successGreen,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Mark Complete',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Static Sections ────────────────────────────────────────────────────────

  Widget _buildCareerGoalCard(String targetRole) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Career Goal',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppColors.mutedText)),
                  const SizedBox(height: 4),
                  Text(targetRole,
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryBlue)),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.stars_rounded,
                    color: AppColors.primaryBlue),
              ),
            ],
          ),
          const Divider(height: 32),
          Row(
            children: [
              const Icon(Icons.info_outline,
                  size: 16, color: AppColors.mutedText),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('Based on your profile settings and interests.',
                    style: TextStyle(color: AppColors.mutedText, fontSize: 12)),
              ),
              TextButton(
                onPressed: () => context.go('/student/profile'),
                style:
                    TextButton.styleFrom(visualDensity: VisualDensity.compact),
                child: const Text('Change Goal',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentSkillsCard(List<String> skills) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your Current Arsenal',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.darkNavy)),
          const SizedBox(height: 4),
          const Text('Skills already in your profile.',
              style: TextStyle(color: AppColors.mutedText, fontSize: 13)),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: skills
                .map((s) => SkillChip(label: s, isSelected: true))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStats(CareerPlan plan) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _statCard('Total Courses', '${plan.courses.length}',
            AppColors.primaryBlue, Icons.library_books_rounded),
        _statCard('Skills to Gain', '${plan.skillsNeeded.length}',
            AppColors.teal, Icons.auto_awesome_rounded),
        _statCard('Learning Time', '${plan.totalHours} hrs',
            AppColors.warningYellow, Icons.timer_rounded),
        _statCard('Est. Completion', '${plan.weeksAt10H} wks',
            AppColors.primaryBlue, Icons.event_available_rounded),
      ],
    );
  }

  Widget _statCard(String label, String value, Color color, IconData icon) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, size: 20, color: color),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(value,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkNavy)),
              Text(label,
                  style: const TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 10,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRequiredSkillsSection(
      List<String> required, List<String> current) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Industry Requirements',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.darkNavy)),
          const SizedBox(height: 4),
          const Text('Skills typically required for this role.',
              style: TextStyle(color: AppColors.mutedText, fontSize: 13)),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: required
                .map((s) => _SkillCheckChip(
                    label: s,
                    isDone: current
                        .map((c) => c.toLowerCase())
                        .contains(s.toLowerCase())))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillsToLearnSection(List<String> missing) {
    if (missing.isEmpty) return const SizedBox.shrink();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your Gap Analysis',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.darkNavy)),
          const SizedBox(height: 4),
          const Text('Missing skills you need to acquire.',
              style: TextStyle(color: AppColors.mutedText, fontSize: 13)),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: missing.map((s) => SkillChip(label: s)).toList(),
          ),
        ],
      ),
    );
  }
}

// ── Skill Check Chip ──────────────────────────────────────────────────────────

class _SkillCheckChip extends StatelessWidget {
  final String label;
  final bool isDone;
  const _SkillCheckChip({required this.label, required this.isDone});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDone
            ? AppColors.successGreen.withValues(alpha: 0.1)
            : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: isDone ? AppColors.successGreen : AppColors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isDone)
            const Icon(Icons.check, color: AppColors.successGreen, size: 14),
          if (isDone) const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                color: isDone ? AppColors.successGreen : AppColors.mutedText,
                fontSize: 12,
                fontWeight: isDone ? FontWeight.bold : FontWeight.normal,
              )),
        ],
      ),
    );
  }
}
