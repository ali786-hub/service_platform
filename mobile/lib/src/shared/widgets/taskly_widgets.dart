import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/taskly_models.dart';
import '../../services/app_controller.dart';

/// Page 12 Spec — 14 Reusable Flutter Widgets for Taskly.
/// Uses `withAlpha` for 100% cross-version Flutter 3.22–3.29+ compatibility.

/// 1. AppLanguageSwitcher
class AppLanguageSwitcher extends StatelessWidget {
  const AppLanguageSwitcher({super.key, this.compact = true});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ctrl = TasklyScope.of(context);
    final c = TasklyColors.of(context);
    if (compact) {
      return InkWell(
        onTap: ctrl.toggleLanguage,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: c.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.cardBorder),
          ),
          child: Text(
            ctrl.isUrdu ? 'EN' : 'اردو',
            style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.scaffoldBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _pill(context, label: 'اردو', active: ctrl.isUrdu, onTap: () => ctrl.setLanguage(true)),
          _pill(context, label: 'English', active: !ctrl.isUrdu, onTap: () => ctrl.setLanguage(false)),
        ],
      ),
    );
  }

  Widget _pill(BuildContext context, {required String label, required bool active, required VoidCallback onTap}) {
    final c = TasklyColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? c.primaryAction : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? c.primaryActionFg : c.textSecondary,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

/// 2. PrimaryActionButton
class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.outlined = false,
    this.danger = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool outlined;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    final bg = danger
        ? (outlined ? c.dangerBg : c.danger)
        : (outlined ? Colors.transparent : c.primaryAction);
    final fg = danger
        ? (outlined ? c.danger : Colors.white)
        : (outlined ? c.textPrimary : c.primaryActionFg);
    final border = danger ? c.danger : (outlined ? c.cardBorder : c.primaryAction);

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: border, width: 1.2),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
            Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

/// 3. ServiceCategoryCard
class ServiceCategoryCard extends StatelessWidget {
  const ServiceCategoryCard({
    super.key,
    required this.category,
    required this.isUrdu,
    required this.selected,
    required this.onTap,
  });

  final ServiceCategory category;
  final bool isUrdu;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? c.primaryAction : c.cardBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: selected ? c.primaryAction : c.secondarySurface.withAlpha(50),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                category.icon,
                color: selected ? c.primaryActionFg : c.accentTeal,
                size: 28,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              category.label(isUrdu),
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

/// 4. JobStatusChip
class JobStatusChip extends StatelessWidget {
  const JobStatusChip({super.key, required this.status, required this.isUrdu});

  final JobStatus status;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    final (label, color) = switch (status) {
      JobStatus.open => (isUrdu ? 'کھلا' : 'Open', c.accentTeal),
      JobStatus.waiting => (isUrdu ? 'انتظار' : 'Waiting', c.warning),
      JobStatus.assigned => (isUrdu ? 'تفویض' : 'Assigned', c.secondarySurface),
      JobStatus.inProgress => (isUrdu ? 'جاری' : 'In Progress', c.secondarySurface),
      JobStatus.completed => (isUrdu ? 'مکمل' : 'Completed', Colors.green.shade700),
      JobStatus.closed => (isUrdu ? 'بند' : 'Closed', c.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// 5. JobSwipeCard
class JobSwipeCard extends StatelessWidget {
  const JobSwipeCard({
    super.key,
    required this.job,
    required this.isUrdu,
    required this.onOpenDetails,
    required this.onReadAloud,
  });

  final ServiceJob job;
  final bool isUrdu;
  final VoidCallback onOpenDetails;
  final VoidCallback onReadAloud;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    return GestureDetector(
      onTap: onOpenDetails,
      child: Container(
        decoration: BoxDecoration(
          color: c.cardBg,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: c.cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 170,
              color: c.secondarySurface.withAlpha(90),
              padding: const EdgeInsets.all(14),
              child: Stack(
                children: [
                  Center(child: Icon(job.category.icon, size: 72, color: c.primaryAction)),
                  if (job.isUrgent)
                    Align(
                      alignment: AlignmentDirectional.topStart,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(color: c.primaryAction, borderRadius: BorderRadius.circular(20)),
                        child: Text(
                          isUrdu ? 'فوری' : 'Urgent',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          job.title(isUrdu),
                          style: TextStyle(color: c.textPrimary, fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                      ),
                      ReadAloudButton(onPressed: onReadAloud),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    job.description(isUrdu),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: c.textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  ProfileInfoRow(
                    icon: Icons.location_on_outlined,
                    label: '${job.approximateArea} • ${job.distanceKm} km',
                  ),
                  const SizedBox(height: 6),
                  ProfileInfoRow(icon: Icons.payments_outlined, label: job.budgetLabel, highlight: true),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(job.postedAgo(isUrdu), style: TextStyle(color: c.textSecondary, fontSize: 12)),
                      if (job.customerVerified)
                        Row(
                          children: [
                            Icon(Icons.verified_user_outlined, size: 15, color: c.accentTeal),
                            const SizedBox(width: 4),
                            Text(
                              isUrdu ? 'تصدیق شدہ گاہک' : 'Verified Customer',
                              style: TextStyle(color: c.accentTeal, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ],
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

/// 6. WorkerProfileCard
class WorkerProfileCard extends StatelessWidget {
  const WorkerProfileCard({
    super.key,
    required this.worker,
    required this.isUrdu,
    required this.onViewProfile,
    required this.onSelect,
  });

  final WorkerProfile worker;
  final bool isUrdu;
  final VoidCallback onViewProfile;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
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
          children: [
            Row(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: c.secondarySurface.withAlpha(64),
                      child: Text(
                        worker.name.substring(0, 1),
                        style: TextStyle(color: c.textPrimary, fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                    ),
                    if (worker.isVerified)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(color: c.accentTeal, shape: BoxShape.circle),
                          child: const Icon(Icons.check, size: 12, color: Colors.white),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(worker.name, style: TextStyle(color: c.textPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
                      Text(worker.category.label(isUrdu), style: TextStyle(color: c.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Icon(Icons.star_rounded, color: c.starGold, size: 20),
                    const SizedBox(width: 3),
                    Text(worker.rating.toStringAsFixed(1), style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w800)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                '${worker.experienceYears} Years Exp  •  ${worker.education}  •  ${worker.completedJobs} Jobs',
                style: TextStyle(color: c.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 42,
                    child: OutlinedButton(
                      onPressed: onViewProfile,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: c.textPrimary,
                        side: BorderSide(color: c.cardBorder),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                      ),
                      child: Text(isUrdu ? 'پروفائل دیکھیں' : 'View Profile', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 42,
                    child: ElevatedButton(
                      onPressed: onSelect,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: c.primaryAction,
                        foregroundColor: c.primaryActionFg,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                      ),
                      child: Text(isUrdu ? 'منتخب کریں' : 'Select', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 7. ProfileInfoRow
class ProfileInfoRow extends StatelessWidget {
  const ProfileInfoRow({
    super.key,
    required this.icon,
    required this.label,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: highlight ? c.primaryAction : c.accentTeal),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: c.textPrimary,
              fontSize: highlight ? 15 : 14,
              fontWeight: highlight ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

/// 8. ImagePickerTile
class ImagePickerTile extends StatelessWidget {
  const ImagePickerTile({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: c.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.cardBorder),
        ),
        child: Row(
          children: [
            Icon(Icons.add_a_photo_outlined, color: c.accentTeal),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

/// 9. VoiceInputButton
class VoiceInputButton extends StatelessWidget {
  const VoiceInputButton({super.key, required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    return IconButton(
      onPressed: onPressed,
      icon: Icon(Icons.mic_none_rounded, color: c.accentTeal),
      tooltip: 'Voice input',
    );
  }
}

/// 10. ReadAloudButton
class ReadAloudButton extends StatelessWidget {
  const ReadAloudButton({super.key, required this.onPressed, this.label});
  final VoidCallback onPressed;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: c.secondarySurface.withAlpha(50),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.cardBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.volume_up_rounded, size: 18, color: c.accentTeal),
            if (label != null) ...[
              const SizedBox(width: 6),
              Text(label!, style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w700, fontSize: 12)),
            ],
          ],
        ),
      ),
    );
  }
}

/// 11. EmptyStatePanel
class EmptyStatePanel extends StatelessWidget {
  const EmptyStatePanel({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: c.accentTeal),
            const SizedBox(height: 12),
            Text(title, style: TextStyle(color: c.textPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(subtitle, textAlign: TextAlign.center, style: TextStyle(color: c.textSecondary)),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: 200,
                child: PrimaryActionButton(label: actionLabel!, onPressed: onAction),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 12. TasklyConfirmationDialog
Future<bool> showTasklyConfirmationDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(cancelLabel)),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(confirmLabel)),
      ],
    ),
  );
  return result ?? false;
}

/// 13. NotificationTile
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.item,
    required this.onMarkRead,
  });

  final AppNotificationItem item;
  final VoidCallback onMarkRead;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    return Card(
      color: c.cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.cardBorder),
      ),
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: c.infoBg,
          child: Icon(Icons.notifications_active_outlined, color: c.accentTeal, size: 20),
        ),
        title: Text(item.title, style: TextStyle(color: c.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
        subtitle: Text(item.timeLabel, style: TextStyle(color: c.textSecondary, fontSize: 11)),
        trailing: item.isRead
            ? Icon(Icons.done_all, size: 18, color: c.textSecondary)
            : TextButton(
                onPressed: onMarkRead,
                child: Text('Mark read', style: TextStyle(color: c.accentTeal, fontWeight: FontWeight.w700)),
              ),
      ),
    );
  }
}

/// 14. TasklyBottomNavBar
class TasklyBottomNavBar extends StatelessWidget {
  const TasklyBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.isWorker,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isWorker;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    final s = TasklyScope.of(context).strings;
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: c.navBg,
      selectedItemColor: c.navActive,
      unselectedItemColor: c.navInactive,
      selectedFontSize: 12,
      unselectedFontSize: 11,
      items: [
        BottomNavigationBarItem(icon: const Icon(Icons.home_outlined), activeIcon: const Icon(Icons.home), label: s.navHome),
        BottomNavigationBarItem(
          icon: Icon(isWorker ? Icons.description_outlined : Icons.work_outline),
          label: isWorker ? s.navRequests : s.navMyJobs,
        ),
        BottomNavigationBarItem(
          icon: Icon(isWorker ? Icons.notifications_none : Icons.chat_bubble_outline),
          label: isWorker ? s.navNotifications : s.navMessages,
        ),
        BottomNavigationBarItem(icon: const Icon(Icons.person_outline), label: s.navProfile),
      ],
    );
  }
}
