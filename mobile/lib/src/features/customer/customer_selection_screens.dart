import 'package:flutter/material.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../models/taskly_models.dart';
import '../../services/app_controller.dart';
import '../../shared/widgets/taskly_widgets.dart';

/// Member 3 (Ali) — Screens 17–20
/// Faithfully implements Ali's finalized Taskly screens (Interested Workers,
/// Worker Profile Details, Send Selection Request, and My Jobs / Bookings).

/// Screen 17: Interested Workers
class InterestedWorkersScreen extends StatelessWidget {
  const InterestedWorkersScreen({super.key, this.job});
  final ServiceJob? job;

  @override
  Widget build(BuildContext context) {
    final ctrl = TasklyScope.of(context);
    final c = TasklyColors.of(context);
    final s = ctrl.strings;
    final activeJob = job ?? (ctrl.jobs.isNotEmpty ? ctrl.jobs.first : null);

    return Scaffold(
      appBar: AppBar(title: Text(s.interestedWorkers)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (activeJob != null)
            Card(
              color: c.cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: c.cardBorder),
              ),
              margin: const EdgeInsets.only(bottom: 14),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            activeJob.title(ctrl.isUrdu),
                            style: TextStyle(color: c.textPrimary, fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: c.primaryAction, borderRadius: BorderRadius.circular(20)),
                          child: Text(
                            '${ctrl.interestedWorkers.length} Interested',
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('${activeJob.approximateArea}  •  ${activeJob.budgetLabel}', style: TextStyle(color: c.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
            ),
          ...ctrl.interestedWorkers.map(
            (worker) => WorkerProfileCard(
              worker: worker,
              isUrdu: ctrl.isUrdu,
              onViewProfile: () => Navigator.pushNamed(
                context,
                AppRoutes.workerProfileDetails,
                arguments: (worker, activeJob),
              ),
              onSelect: () => Navigator.pushNamed(
                context,
                AppRoutes.sendSelectionRequest,
                arguments: (worker, activeJob),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: TasklyBottomNavBar(
        currentIndex: 1,
        isWorker: false,
        onTap: (i) => _handleCustomerNav(context, i),
      ),
    );
  }
}

/// Screen 18: Worker Profile Details
class WorkerProfileDetailsScreen extends StatelessWidget {
  const WorkerProfileDetailsScreen({super.key, this.worker, this.job});
  final WorkerProfile? worker;
  final ServiceJob? job;

  @override
  Widget build(BuildContext context) {
    final ctrl = TasklyScope.of(context);
    final c = TasklyColors.of(context);
    final s = ctrl.strings;
    final activeWorker = worker ?? ctrl.interestedWorkers.first;
    final activeJob = job ?? ctrl.jobs.first;

    return Scaffold(
      appBar: AppBar(title: Text(s.providerProfile)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Center(
            child: Column(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: c.secondarySurface.withAlpha(64),
                      child: Text(
                        activeWorker.name.substring(0, 1),
                        style: TextStyle(color: c.textPrimary, fontSize: 34, fontWeight: FontWeight.w800),
                      ),
                    ),
                    if (activeWorker.isVerified)
                      Positioned(
                        bottom: 2,
                        right: 2,
                        child: CircleAvatar(
                          radius: 13,
                          backgroundColor: c.accentTeal,
                          child: const Icon(Icons.check, size: 15, color: Colors.white),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(activeWorker.name, style: TextStyle(color: c.textPrimary, fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                if (activeWorker.isVerified)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: c.infoBg, borderRadius: BorderRadius.circular(20)),
                    child: Text(
                      '✓ ${s.verifiedProvider}',
                      style: TextStyle(color: c.accentTeal, fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 6),
                Text(activeWorker.category.label(ctrl.isUrdu), style: TextStyle(color: c.textSecondary, fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: c.cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: c.cardBorder),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  _MetricCol(icon: Icons.work_outline, value: '${activeWorker.experienceYears} Years', label: 'Experience'),
                  _MetricCol(icon: Icons.school_outlined, value: activeWorker.education, label: 'Education'),
                  _MetricCol(icon: Icons.star_rounded, value: activeWorker.rating.toStringAsFixed(1), label: 'Rating', isGold: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text('Skills', style: TextStyle(color: c.textPrimary, fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: activeWorker.skills
                .map((sk) => Chip(
                      backgroundColor: c.infoBg,
                      side: BorderSide(color: c.infoBorder),
                      label: Text(sk, style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600)),
                    ))
                .toList(),
          ),
          const SizedBox(height: 14),
          ProfileInfoRow(icon: Icons.workspace_premium_outlined, label: '${activeWorker.completedJobs} Completed Jobs'),
          const SizedBox(height: 8),
          ProfileInfoRow(icon: Icons.location_on_outlined, label: 'Service Areas: ${activeWorker.serviceAreas.join(', ')}'),
          const SizedBox(height: 8),
          ProfileInfoRow(icon: Icons.calendar_today_outlined, label: 'Availability: ${activeWorker.availability}'),
          const SizedBox(height: 14),
          Card(
            color: c.cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: c.cardBorder),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Recent Review', style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w800)),
                      Row(children: List.generate(5, (_) => Icon(Icons.star_rounded, size: 16, color: c.starGold))),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(activeWorker.recentReview, style: TextStyle(color: c.textSecondary, fontSize: 13)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.infoBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.infoBorder),
            ),
            child: Row(
              children: [
                Icon(Icons.lock_outline_rounded, color: c.accentTeal),
                const SizedBox(width: 10),
                Expanded(child: Text(s.privacyPhoneNote, style: TextStyle(color: c.textPrimary, fontSize: 12))),
              ],
            ),
          ),
          const SizedBox(height: 18),
          PrimaryActionButton(
            label: s.sendRequest,
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.sendSelectionRequest,
              arguments: (activeWorker, activeJob),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCol extends StatelessWidget {
  const _MetricCol({
    required this.icon,
    required this.value,
    required this.label,
    this.isGold = false,
  });

  final IconData icon;
  final String value;
  final String label;
  final bool isGold;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: isGold ? c.starGold : c.accentTeal, size: 22),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
          Text(label, style: TextStyle(color: c.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}

/// Screen 19: Send Selection Request
class SendSelectionRequestScreen extends StatelessWidget {
  const SendSelectionRequestScreen({super.key, this.worker, this.job});
  final WorkerProfile? worker;
  final ServiceJob? job;

  @override
  Widget build(BuildContext context) {
    final ctrl = TasklyScope.of(context);
    final c = TasklyColors.of(context);
    final s = ctrl.strings;
    final activeWorker = worker ?? ctrl.interestedWorkers.first;
    final activeJob = job ?? ctrl.jobs.first;

    return Scaffold(
      appBar: AppBar(title: Text(s.sendSelectionRequest)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            color: c.cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: c.cardBorder),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: c.secondarySurface.withAlpha(64),
                child: Text(activeWorker.name.substring(0, 1), style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w800)),
              ),
              title: Text(activeWorker.name, style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w800)),
              subtitle: Text(
                '${activeWorker.category.label(ctrl.isUrdu)} • ★ ${activeWorker.rating} • ${activeWorker.completedJobs} Jobs',
                style: TextStyle(color: c.textSecondary, fontSize: 12),
              ),
              trailing: Chip(
                backgroundColor: c.infoBg,
                label: Text('Selected', style: TextStyle(color: c.accentTeal, fontWeight: FontWeight.w700, fontSize: 11)),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            color: c.cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: c.cardBorder),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Job Summary', style: TextStyle(color: c.textPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 14),
                  ProfileInfoRow(icon: Icons.build_outlined, label: '${activeJob.title(ctrl.isUrdu)} — ${activeJob.description(ctrl.isUrdu)}'),
                  const SizedBox(height: 12),
                  ProfileInfoRow(icon: Icons.location_on_outlined, label: 'Approximate Location: ${activeJob.approximateArea}'),
                  const SizedBox(height: 12),
                  ProfileInfoRow(icon: Icons.payments_outlined, label: 'Budget Summary: ${activeJob.budgetLabel}', highlight: true),
                  const SizedBox(height: 12),
                  const ProfileInfoRow(icon: Icons.schedule_rounded, label: 'Request Expiry: Expires in 24 hours'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.infoBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.infoBorder),
            ),
            child: Row(
              children: [
                Icon(Icons.verified_user_outlined, color: c.accentTeal),
                const SizedBox(width: 10),
                Expanded(child: Text(s.firstAcceptanceNote, style: TextStyle(color: c.textPrimary, fontSize: 12))),
              ],
            ),
          ),
          const SizedBox(height: 22),
          PrimaryActionButton(
            label: s.sendRequest,
            icon: Icons.check_rounded,
            onPressed: () async {
              final ok = await showTasklyConfirmationDialog(
                context,
                title: s.sendSelectionRequest,
                message: 'Send hiring request to ${activeWorker.name} for ${activeJob.title(ctrl.isUrdu)}?',
                confirmLabel: s.sendRequest,
                cancelLabel: s.cancel,
              );
              if (ok && context.mounted) {
                final sent = await TasklyScope.perform(
                  context, () => ctrl.sendSelectionRequest(activeWorker, activeJob),
                );
                if (!sent || !context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Selection request sent to ${activeWorker.name}!')),
                );
                Navigator.pushNamedAndRemoveUntil(context, AppRoutes.myJobs, (_) => false);
              }
            },
          ),
          const SizedBox(height: 10),
          PrimaryActionButton(label: s.cancel, outlined: true, onPressed: () => Navigator.pop(context)),
        ],
      ),
    );
  }
}

/// Screen 20: My Jobs / Bookings
class MyJobsScreen extends StatefulWidget {
  const MyJobsScreen({super.key});

  @override
  State<MyJobsScreen> createState() => _MyJobsScreenState();
}

class _MyJobsScreenState extends State<MyJobsScreen> {
  JobStatus? _selectedStatus;

  @override
  Widget build(BuildContext context) {
    final ctrl = TasklyScope.of(context);
    final c = TasklyColors.of(context);
    final s = ctrl.strings;
    final filtered = _selectedStatus == null
        ? ctrl.jobs
        : ctrl.jobs.where((j) => j.status == _selectedStatus).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(s.navMyJobs),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.chatNotifications),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 54,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              children: [
                _chip(null, 'All'),
                _chip(JobStatus.open, 'Open'),
                _chip(JobStatus.waiting, 'Waiting'),
                _chip(JobStatus.assigned, 'Assigned'),
                _chip(JobStatus.inProgress, 'In Progress'),
                _chip(JobStatus.completed, 'Completed'),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyStatePanel(
                    icon: Icons.work_outline,
                    title: 'No jobs in this status',
                    subtitle: 'Post a new job or clear the filter to view all bookings.',
                    actionLabel: s.postAJob,
                    onAction: () => Navigator.pushNamed(context, AppRoutes.postJob),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, idx) {
                      final job = filtered[idx];
                      return Card(
                        color: c.cardBg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: c.cardBorder),
                        ),
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      job.title(ctrl.isUrdu),
                                      style: TextStyle(color: c.textPrimary, fontSize: 16, fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                  JobStatusChip(status: job.status, isUrdu: ctrl.isUrdu),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text('${job.approximateArea}  •  ${job.budgetLabel}', style: TextStyle(color: c.textSecondary, fontSize: 13)),
                              const SizedBox(height: 4),
                              Text(
                                job.assignedWorkerName != null
                                    ? 'Assigned / Requested: ${job.assignedWorkerName}'
                                    : '${job.interestedCount} Workers Interested  •  ${job.postedAgo(ctrl.isUrdu)}',
                                style: TextStyle(color: c.textSecondary, fontSize: 12),
                              ),
                              const SizedBox(height: 10),
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: OutlinedButton(
                                  onPressed: () {
                                    final assignment = ctrl.activeAssignments
                                        .where((item) => item.jobId == job.id)
                                        .firstOrNull;
                                    Navigator.pushNamed(
                                      context,
                                      assignment == null ? AppRoutes.interestedWorkers : AppRoutes.workProgress,
                                      arguments: assignment == null ? job : assignment.id,
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: c.accentTeal,
                                    side: BorderSide(color: c.accentTeal),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  child: Text(s.viewDetails, style: const TextStyle(fontWeight: FontWeight.w700)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: PrimaryActionButton(
              label: s.postAnotherJob,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.postJob),
            ),
          ),
        ],
      ),
      bottomNavigationBar: TasklyBottomNavBar(
        currentIndex: 1,
        isWorker: false,
        onTap: (i) => _handleCustomerNav(context, i),
      ),
    );
  }

  Widget _chip(JobStatus? status, String label) {
    final c = TasklyColors.of(context);
    final active = _selectedStatus == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: active,
        selectedColor: c.primaryAction,
        labelStyle: TextStyle(
          color: active ? Colors.white : c.textPrimary,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        onSelected: (_) => setState(() => _selectedStatus = status),
      ),
    );
  }
}

void _handleCustomerNav(BuildContext context, int index) {
  switch (index) {
    case 0:
      Navigator.pushNamed(context, AppRoutes.customerHome);
    case 1:
      Navigator.pushNamed(context, AppRoutes.myJobs);
    case 2:
      Navigator.pushNamed(context, AppRoutes.chatNotifications);
    case 3:
      Navigator.pushNamed(context, AppRoutes.profileSettings);
  }
}
