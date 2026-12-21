import 'package:flutter/material.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../models/taskly_models.dart';
import '../../services/app_controller.dart';
import '../../shared/widgets/taskly_widgets.dart';

/// Member 2 (Saif) — Screens 09–12 (Worker Workflow)
/// Unified with the Tri-Taste Theme Engine and connected to Hamna's 05–08
/// and Ali's 21–22 screens.

/// Screen 09: Worker's My Requests (filter pills + Read Aloud + details dialog)
class WorkerRequestsScreen extends StatefulWidget {
  const WorkerRequestsScreen({super.key});

  @override
  State<WorkerRequestsScreen> createState() => _WorkerRequestsScreenState();
}

class _WorkerRequestsScreenState extends State<WorkerRequestsScreen> {
  ResponseStatus? _filter;

  String _filterLabel(bool isUrdu, ResponseStatus? status) {
    switch (status) {
      case null:
        return isUrdu ? 'سب' : 'All';
      case ResponseStatus.pending:
        return isUrdu ? 'زیر التواء' : 'Pending';
      case ResponseStatus.selected:
        return isUrdu ? 'منتخب' : 'Selected';
      case ResponseStatus.notSelected:
        return isUrdu ? 'مسترد' : 'Not Selected';
      case ResponseStatus.closed:
        return isUrdu ? 'بند' : 'Closed';
    }
  }

  void _readSummary(BuildContext context, TasklyController ctrl) {
    final total = ctrl.workerRequests.length;
    final pending = ctrl.workerRequests
        .where((r) => r.status == ResponseStatus.pending)
        .length;
    final selected = ctrl.workerRequests
        .where((r) => r.status == ResponseStatus.selected)
        .length;
    final msg = ctrl.isUrdu
        ? 'آپ کی $total درخواستیں ہیں: $pending زیر التواء اور $selected منتخب۔'
        : 'You have $total job requests: $pending pending and $selected selected.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    final ctrl = TasklyScope.of(context);
    final s = ctrl.strings;
    final filtered = _filter == null
        ? ctrl.workerRequests
        : ctrl.workerRequests.where((r) => r.status == _filter).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(s.myRequests),
        actions: [
          IconButton(
            tooltip: s.hiringRequests,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.mark_email_unread_outlined),
                if (ctrl.openHiringRequestCount > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: c.primaryAction,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${ctrl.openHiringRequestCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.hiringRequests),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        null,
                        ResponseStatus.pending,
                        ResponseStatus.selected,
                        ResponseStatus.notSelected,
                        ResponseStatus.closed,
                      ].map((status) {
                        final active = _filter == status;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(_filterLabel(ctrl.isUrdu, status)),
                            selected: active,
                            selectedColor: c.primaryAction,
                            labelStyle: TextStyle(
                              color: active ? Colors.white : c.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                            onSelected: (_) => setState(() => _filter = status),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                ReadAloudButton(
                  label: s.listen,
                  onPressed: () => _readSummary(context, ctrl),
                ),
              ],
            ),
          ),
          if (ctrl.openHiringRequestCount > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
              child: InkWell(
                onTap: () => Navigator.pushNamed(context, AppRoutes.hiringRequests),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.infoBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: c.infoBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.notifications_active_rounded, color: c.primaryAction),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          ctrl.isUrdu
                              ? '${ctrl.openHiringRequestCount} نئی کام کی پیشکشیں منتظر ہیں — دیکھیں'
                              : '${ctrl.openHiringRequestCount} hiring offers waiting for your reply — View',
                          style: TextStyle(
                            color: c.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: c.accentTeal),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyStatePanel(
                    icon: Icons.inbox_outlined,
                    title: ctrl.isUrdu ? 'کوئی درخواست نہیں' : 'No requests here',
                    subtitle: ctrl.isUrdu
                        ? 'نئے کام دیکھنے کے لیے سوائپ فیڈ کھولیں۔'
                        : 'Browse nearby jobs in the swipe feed to apply.',
                    actionLabel: s.newJobs,
                    onAction: () => Navigator.pushNamed(context, AppRoutes.swipeJobFeed),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final r = filtered[i];
                      return _WorkerRequestCard(
                        item: r,
                        isUrdu: ctrl.isUrdu,
                        onTap: () => _showDetails(context, r, ctrl.isUrdu),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: TasklyBottomNavBar(
        currentIndex: 1,
        isWorker: true,
        onTap: (i) {
          if (i == 0) Navigator.pushNamed(context, AppRoutes.workerHome);
          if (i == 2) Navigator.pushNamed(context, AppRoutes.chatNotifications);
          if (i == 3) Navigator.pushNamed(context, AppRoutes.profileSettings);
        },
      ),
    );
  }

  void _showDetails(BuildContext context, WorkerRequestItem item, bool isUrdu) {
    final c = TasklyColors.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.cardBg,
        title: Text(item.title(isUrdu), style: TextStyle(color: c.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${isUrdu ? 'علاقہ' : 'Area'}: ${item.area(isUrdu)} (${item.distanceKm.toStringAsFixed(1)} km)',
              style: TextStyle(color: c.textSecondary),
            ),
            const SizedBox(height: 6),
            Text(
              '${isUrdu ? 'بجٹ' : 'Budget'}: Rs. ${item.budgetPkr}',
              style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Text(
              isUrdu
                  ? 'آپ کی محفوظ شدہ کاریگر پروفائل خودکار طور پر منسلک کر دی گئی ہے۔'
                  : 'Your saved worker profile was attached automatically.',
              style: TextStyle(color: c.textSecondary, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isUrdu ? 'بند کریں' : 'Close'),
          ),
        ],
      ),
    );
  }
}

class _WorkerRequestCard extends StatelessWidget {
  const _WorkerRequestCard({
    required this.item,
    required this.isUrdu,
    required this.onTap,
  });

  final WorkerRequestItem item;
  final bool isUrdu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    final statusColor = switch (item.status) {
      ResponseStatus.selected => c.accentTeal,
      ResponseStatus.pending => c.warning,
      ResponseStatus.notSelected => c.danger,
      ResponseStatus.closed => c.textSecondary,
    };
    final statusLabel = switch (item.status) {
      ResponseStatus.selected => isUrdu ? 'منتخب' : 'Selected',
      ResponseStatus.pending => isUrdu ? 'زیر التواء' : 'Pending',
      ResponseStatus.notSelected => isUrdu ? 'مسترد' : 'Not Selected',
      ResponseStatus.closed => isUrdu ? 'بند' : 'Closed',
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.cardBorder),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                item.category.imageAsset,
                width: 58,
                height: 58,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 58,
                  height: 58,
                  color: c.infoBg,
                  child: Icon(item.category.icon, color: c.accentTeal),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title(isUrdu),
                    style: TextStyle(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.area(isUrdu)} • ${item.distanceKm.toStringAsFixed(1)} km',
                    style: TextStyle(color: c.textSecondary, fontSize: 12.5),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        'Rs. ${item.budgetPkr}',
                        style: TextStyle(
                          color: c.primaryAction,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withAlpha(32),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          statusLabel,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen 10: Received Hiring Requests (worker accepts or declines customer offer)
class HiringRequestsScreen extends StatelessWidget {
  const HiringRequestsScreen({super.key});

  Future<void> _confirmAccept(
    BuildContext context,
    TasklyController ctrl,
    SelectionRequestItem req,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctrl.isUrdu ? 'کام کی پیشکش قبول کریں؟' : 'Accept Hiring Request?'),
        content: Text(
          ctrl.isUrdu
              ? 'کیا آپ ${req.customerName} کا کام (${req.budgetLabel}) قبول کرنا چاہتے ہیں؟ قبول کرنے پر کسٹمر کا نمبر اور پتہ کھل جائے گا۔'
              : 'Accept "${req.serviceTitle}" from ${req.customerName} (${req.budgetLabel})? Accepting unlocks the customer phone and address.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctrl.strings.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctrl.strings.acceptRequest),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      final accepted = await TasklyScope.perform(context, () => ctrl.acceptHiringRequest(req.id));
      if (!accepted || !context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ctrl.isUrdu
                ? 'کام منظور ہوگیا! میرا جاری کام میں شامل کر دیا گیا۔'
                : 'Offer accepted! Added to My Active Work.',
          ),
        ),
      );
      Navigator.pushNamed(context, AppRoutes.activeWork);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    final ctrl = TasklyScope.of(context);
    final s = ctrl.strings;
    final openOffers =
        ctrl.incomingRequests.where((r) => !r.isAccepted && !r.isDeclined).toList();

    return Scaffold(
      appBar: AppBar(title: Text(s.hiringRequests)),
      body: openOffers.isEmpty
          ? EmptyStatePanel(
              icon: Icons.verified_outlined,
              title: ctrl.isUrdu ? 'کوئی نئی پیشکش نہیں' : 'No pending offers',
              subtitle: ctrl.isUrdu
                  ? 'جب کوئی گاہک آپ کو منتخب کرے گا تو یہاں نظر آئے گا۔'
                  : 'When a customer selects you for a job, it will appear here.',
              actionLabel: s.myWork,
              onAction: () => Navigator.pushNamed(context, AppRoutes.activeWork),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: openOffers.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (_, i) {
                final req = openOffers[i];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: c.cardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: c.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: c.warning.withAlpha(32),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.timer_outlined, size: 14, color: c.warning),
                                const SizedBox(width: 4),
                                Text(
                                  req.expiresInLabel,
                                  style: TextStyle(
                                    color: c.warning,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Text(
                            req.budgetLabel,
                            style: TextStyle(
                              color: c.primaryAction,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        req.serviceTitle,
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.person_outline, size: 16, color: c.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            req.customerName,
                            style: TextStyle(
                              color: c.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (req.customerVerified) ...[
                            const SizedBox(width: 6),
                            Icon(Icons.verified, size: 16, color: c.accentTeal),
                          ],
                          const SizedBox(width: 8),
                          Icon(Icons.star_rounded, size: 16, color: c.starGold),
                          Text(
                            req.customerRating.toStringAsFixed(1),
                            style: TextStyle(
                              color: c.textSecondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        req.approximateArea,
                        style: TextStyle(color: c.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: c.infoBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          req.note,
                          style: TextStyle(color: c.textPrimary, fontSize: 13),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => TasklyScope.perform(context, () => ctrl.declineHiringRequest(req.id)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: c.danger,
                                side: BorderSide(color: c.danger),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(s.declineRequest),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: PrimaryActionButton(
                              label: s.acceptRequest,
                              icon: Icons.check_rounded,
                              onPressed: () => _confirmAccept(context, ctrl, req),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

/// Screen 11: My Active Work (confirmed jobs for worker)
class ActiveWorkScreen extends StatelessWidget {
  const ActiveWorkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    final ctrl = TasklyScope.of(context);
    final s = ctrl.strings;

    return Scaffold(
      appBar: AppBar(title: Text(s.myWork)),
      body: ctrl.activeAssignments.isEmpty
          ? EmptyStatePanel(
              icon: Icons.work_outline_rounded,
              title: ctrl.isUrdu ? 'ابھی کوئی جاری کام نہیں' : 'No active work yet',
              subtitle: ctrl.isUrdu
                  ? 'کوئی پیشکش قبول کریں، وہ یہاں نظر آئے گی۔'
                  : 'Accept a hiring request and it will appear here.',
              actionLabel: s.hiringRequests,
              onAction: () => Navigator.pushNamed(context, AppRoutes.hiringRequests),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: ctrl.activeAssignments.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final work = ctrl.activeAssignments[i];
                return InkWell(
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.workProgress,
                    arguments: work.id,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: c.cardBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: c.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              work.referenceCode,
                              style: TextStyle(
                                color: c.accentTeal,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                              ),
                            ),
                            const Spacer(),
                            _AssignmentChip(status: work.status, isUrdu: ctrl.isUrdu),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          work.jobTitle,
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${work.customerName} • ${work.area} • ${work.scheduledLabel}',
                          style: TextStyle(color: c.textSecondary, fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              work.budgetLabel,
                              style: TextStyle(
                                color: c.primaryAction,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              ctrl.isUrdu ? 'پیشرفت دیکھیں ←' : 'Track Progress →',
                              style: TextStyle(
                                color: c.accentTeal,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: TasklyBottomNavBar(
        currentIndex: 0,
        isWorker: true,
        onTap: (i) {
          if (i == 0) Navigator.pushNamed(context, AppRoutes.workerHome);
          if (i == 1) Navigator.pushNamed(context, AppRoutes.workerRequests);
          if (i == 2) Navigator.pushNamed(context, AppRoutes.chatNotifications);
          if (i == 3) Navigator.pushNamed(context, AppRoutes.profileSettings);
        },
      ),
    );
  }
}

/// Screen 12: Work Progress & Completion (3-step stepper + unlocked contact + completion photo)
class WorkProgressScreen extends StatelessWidget {
  const WorkProgressScreen({super.key, this.assignmentId});

  final String? assignmentId;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    final ctrl = TasklyScope.of(context);
    final s = ctrl.strings;

    final ActiveAssignment? work = ctrl.activeAssignments.isEmpty
        ? null
        : ctrl.activeAssignments.firstWhere(
            (a) => a.id == assignmentId,
            orElse: () => ctrl.activeAssignments.first,
          );

    if (work == null) {
      return Scaffold(
        appBar: AppBar(title: Text(ctrl.isUrdu ? 'کام کی پیشرفت' : 'Work Progress')),
        body: EmptyStatePanel(
          icon: Icons.search_off_rounded,
          title: ctrl.isUrdu ? 'کام نہیں ملا' : 'Assignment not found',
          subtitle: ctrl.isUrdu
              ? 'واپس جاری کام کی فہرست میں جائیں۔'
              : 'Return to My Active Work to view confirmed jobs.',
        ),
      );
    }

    final stepIndex = switch (work.status) {
      AssignmentStatus.accepted => 0,
      AssignmentStatus.inProgress => 1,
      AssignmentStatus.workDone || AssignmentStatus.completed => 2,
    };
    final customer = ctrl.isLive && ctrl.role == UserRole.client;
    final canAdvance = customer
        ? work.status == AssignmentStatus.workDone
        : stepIndex < 2;

    return Scaffold(
      appBar: AppBar(
        title: Text('${work.referenceCode} • ${ctrl.isUrdu ? 'پیشرفت' : 'Progress'}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  work.jobTitle,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _StepDot(
                      label: ctrl.isUrdu ? 'منظور' : 'Accepted',
                      done: stepIndex >= 0,
                    ),
                    Expanded(
                      child: Container(
                        height: 3,
                        color: stepIndex >= 1 ? c.primaryAction : c.cardBorder,
                      ),
                    ),
                    _StepDot(
                      label: ctrl.isUrdu ? 'جاری' : 'In Progress',
                      done: stepIndex >= 1,
                    ),
                    Expanded(
                      child: Container(
                        height: 3,
                        color: stepIndex >= 2 ? c.primaryAction : c.cardBorder,
                      ),
                    ),
                    _StepDot(
                      label: ctrl.isUrdu ? 'مکمل' : 'Completed',
                      done: stepIndex >= 2,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.infoBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.infoBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lock_open_rounded, color: c.accentTeal, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      ctrl.isUrdu ? 'کسٹمر رابطہ کھل گیا' : 'Customer Contact Unlocked',
                      style: TextStyle(
                        color: c.accentTeal,
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ProfileInfoRow(
                  icon: Icons.person_outline,
                  label: '${ctrl.isUrdu ? 'کسٹمر' : 'Customer'}: ${work.customerName}',
                ),
                ProfileInfoRow(
                  icon: Icons.phone_outlined,
                  label: '${ctrl.isUrdu ? 'فون' : 'Phone'}: ${work.customerPhone}',
                  highlight: true,
                ),
                ProfileInfoRow(
                  icon: Icons.location_on_outlined,
                  label: '${ctrl.isUrdu ? 'پتہ' : 'Address'}: ${work.address}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ImagePickerTile(
            label: work.completionPhotoName == null
                ? (ctrl.isUrdu ? 'مکمل کام کی تصویر شامل کریں' : 'Attach Completion Photo (Optional)')
                : '${ctrl.isUrdu ? 'تصویر منسلک:' : 'Attached:'} ${work.completionPhotoName}',
            onTap: () {
              ctrl.attachCompletionPhoto(work.id, 'completed_work_photo.jpg');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    ctrl.isUrdu ? 'کام کی تصویر منسلک کر دی گئی۔' : 'Completion photo attached.',
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.chatNotifications, arguments: work.id),
                  icon: const Icon(Icons.chat_bubble_outline_rounded),
                  label: Text(s.navMessages),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: PrimaryActionButton(
                  label: work.status == AssignmentStatus.workDone && !customer
                      ? s.t('تصدیق کا انتظار ہے', 'Awaiting confirmation')
                      : customer && canAdvance
                          ? s.markCompleted
                          : stepIndex == 0
                              ? s.startWork
                              : stepIndex == 1
                                  ? s.markCompleted
                                  : s.t('مکمل ہو چکا', 'Completed'),
                  icon: stepIndex == 0
                      ? Icons.play_arrow_rounded
                      : Icons.check_circle_rounded,
                  onPressed: !canAdvance
                      ? null
                      : () async {
                          final next = customer
                              ? AssignmentStatus.completed
                              : stepIndex == 0
                              ? AssignmentStatus.inProgress
                              : (ctrl.isLive ? AssignmentStatus.workDone : AssignmentStatus.completed);
                          final updated = await TasklyScope.perform(context, () => ctrl.updateAssignmentStatus(work.id, next));
                          if (!updated || !context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                next == AssignmentStatus.inProgress
                                    ? (ctrl.isUrdu ? 'کام شروع کر دیا گیا!' : 'Work started!')
                                    : (ctrl.isUrdu ? 'کام مکمل قرار دیا گیا!' : 'Marked completed!'),
                              ),
                            ),
                          );
                        },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: done ? c.primaryAction : c.cardBorder,
            shape: BoxShape.circle,
          ),
          child: Icon(
            done ? Icons.check : Icons.circle,
            size: done ? 16 : 8,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            color: done ? c.textPrimary : c.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _AssignmentChip extends StatelessWidget {
  const _AssignmentChip({required this.status, required this.isUrdu});

  final AssignmentStatus status;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    final label = switch (status) {
      AssignmentStatus.accepted => isUrdu ? 'منظور شدہ' : 'Accepted',
      AssignmentStatus.inProgress => isUrdu ? 'جاری ہے' : 'In Progress',
      AssignmentStatus.workDone || AssignmentStatus.completed =>
        isUrdu ? 'مکمل' : 'Completed',
    };
    final color = status == AssignmentStatus.completed ? c.accentTeal : c.primaryAction;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
