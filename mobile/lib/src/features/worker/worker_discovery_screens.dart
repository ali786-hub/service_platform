import 'package:flutter/material.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../models/taskly_models.dart';
import '../../services/app_controller.dart';
import '../../shared/widgets/taskly_widgets.dart';

/// Member 1 (Hamna) — Screens 05–08
/// Faithfully implements Taskly – Screens 01–08.pdf (Worker Home, Swipe Feed,
/// Job Details, and Worker Profile Setup).

/// Screen 05: Worker Home Screen
class WorkerHomeScreen extends StatelessWidget {
  const WorkerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = TasklyScope.of(context);
    final c = TasklyColors.of(context);
    final s = ctrl.strings;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: c.secondarySurface,
                  child: Icon(Icons.person_outline, color: c.textPrimary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('السلام علیکم', style: TextStyle(color: c.textSecondary, fontSize: 13)),
                      Text('علی احمد', style: TextStyle(color: c.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.chatNotifications),
                  icon: Icon(Icons.notifications_none_rounded, color: c.textPrimary),
                ),
                const SizedBox(width: 4),
                const AppLanguageSwitcher(),
              ],
            ),
            const SizedBox(height: 22),
            InkWell(
              onTap: () => Navigator.pushNamed(context, AppRoutes.swipeJobFeed),
              borderRadius: BorderRadius.circular(22),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                decoration: BoxDecoration(color: c.primaryAction, borderRadius: BorderRadius.circular(22)),
                child: Column(
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(color: c.scaffoldBg, borderRadius: BorderRadius.circular(18)),
                      child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 38),
                    ),
                    const SizedBox(height: 14),
                    Text(s.newJobs, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('New Jobs · ${ctrl.jobs.length} near you', style: const TextStyle(color: Colors.white70, fontSize: 14)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _WorkerTile(
                    icon: Icons.description_outlined,
                    title: s.myRequests,
                    subtitle: 'My Requests',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.workerRequests),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _WorkerTile(
                    icon: Icons.build_outlined,
                    title: s.myWork,
                    subtitle: 'My Work',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.activeWork),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: () => Navigator.pushNamed(context, AppRoutes.workerProfileSetup),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: c.cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.cardBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: c.secondarySurface, borderRadius: BorderRadius.circular(14)),
                      child: Icon(Icons.person_outline, color: c.textPrimary),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.myProfile, style: TextStyle(color: c.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
                          Text('My Profile', style: TextStyle(color: c.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: c.textSecondary),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: TasklyBottomNavBar(
        currentIndex: 0,
        isWorker: true,
        onTap: (i) {
          if (i == 1) Navigator.pushNamed(context, AppRoutes.workerRequests);
          if (i == 2) Navigator.pushNamed(context, AppRoutes.chatNotifications);
          if (i == 3) Navigator.pushNamed(context, AppRoutes.profileSettings);
        },
      ),
    );
  }
}

class _WorkerTile extends StatelessWidget {
  const _WorkerTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 14),
        decoration: BoxDecoration(
          color: c.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.cardBorder),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: c.secondarySurface, borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: c.textPrimary, size: 28),
            ),
            const SizedBox(height: 12),
            Text(title, style: TextStyle(color: c.textPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(subtitle, style: TextStyle(color: c.textSecondary, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

/// Screen 06: Swipe Job Feed
class SwipeJobFeedScreen extends StatelessWidget {
  const SwipeJobFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = TasklyScope.of(context);
    final c = TasklyColors.of(context);
    final s = ctrl.strings;
    final job = ctrl.currentSwipeJob;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.newJobs),
        actions: [
          if (ctrl.canUndoSwipe)
            IconButton(
              onPressed: () => TasklyScope.perform(context, ctrl.undoLastSwipe),
              icon: const Icon(Icons.undo_rounded),
              tooltip: 'Undo last skip',
            ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.filter_list_rounded)),
        ],
      ),
      body: job == null
          ? EmptyStatePanel(
              icon: Icons.work_off_outlined,
              title: s.t('ابھی کوئی نیا کام نہیں', 'No more jobs right now'),
              subtitle: s.t('تھوڑی دیر بعد دوبارہ چیک کریں', 'Check back soon for new nearby jobs.'),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Expanded(
                    child: Dismissible(
                      key: ValueKey(job.id),
                      confirmDismiss: ctrl.isLive ? (dir) async {
                        await TasklyScope.perform(context, () => ctrl.swipeJob(
                          interested: dir == DismissDirection.startToEnd, selectedJob: job,
                        ));
                        return false;
                      } : null,
                      onDismissed: ctrl.isLive ? null : (dir) =>
                        ctrl.swipeJob(interested: dir == DismissDirection.startToEnd),
                      child: JobSwipeCard(
                        job: job,
                        isUrdu: ctrl.isUrdu,
                        onOpenDetails: () => Navigator.pushNamed(context, AppRoutes.jobDetails, arguments: job),
                        onReadAloud: () => ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Reading aloud: ${job.title(ctrl.isUrdu)}')),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: PrimaryActionButton(
                          label: s.skip,
                          icon: Icons.close_rounded,
                          outlined: true,
                          onPressed: () => TasklyScope.perform(context, () => ctrl.swipeJob(interested: false)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryActionButton(
                          label: s.interested,
                          icon: Icons.check_rounded,
                          onPressed: () async {
                            final ok = await TasklyScope.perform(context, () => ctrl.swipeJob(interested: true));
                            if (!ok || !context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: c.primaryAction,
                                content: Text(s.t('آپ کی پروفائل بھیج دی گئی', 'Interest sent with your saved profile')),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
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

/// Screen 07: Job Details
class JobDetailsScreen extends StatelessWidget {
  const JobDetailsScreen({super.key, this.job});
  final ServiceJob? job;

  @override
  Widget build(BuildContext context) {
    final ctrl = TasklyScope.of(context);
    final c = TasklyColors.of(context);
    final s = ctrl.strings;
    final activeJob = job ?? (ctrl.jobs.isNotEmpty ? ctrl.jobs.first : null);
    if (activeJob == null) return const Scaffold();

    return Scaffold(
      appBar: AppBar(title: Text(s.t('کام کی تفصیل', 'Job Details'))),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: c.secondarySurface.withAlpha(90),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Stack(
              children: [
                Center(child: Icon(activeJob.category.icon, size: 72, color: c.primaryAction)),
                if (activeJob.isUrgent)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(color: c.primaryAction, borderRadius: BorderRadius.circular(20)),
                      child: Text(s.urgent, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  activeJob.title(ctrl.isUrdu),
                  style: TextStyle(color: c.textPrimary, fontSize: 22, fontWeight: FontWeight.w800),
                ),
              ),
              ReadAloudButton(
                label: s.listen,
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Reading: ${activeJob.description(ctrl.isUrdu)}')),
                ),
              ),
            ],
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
                children: [
                  ProfileInfoRow(icon: Icons.location_on_outlined, label: activeJob.approximateArea),
                  const SizedBox(height: 10),
                  ProfileInfoRow(icon: Icons.payments_outlined, label: activeJob.budgetLabel, highlight: true),
                  const SizedBox(height: 10),
                  ProfileInfoRow(icon: Icons.schedule_rounded, label: activeJob.postedAgo(ctrl.isUrdu)),
                  const SizedBox(height: 10),
                  ProfileInfoRow(icon: Icons.verified_user_outlined, label: s.verifiedCustomer),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(activeJob.description(ctrl.isUrdu), style: TextStyle(color: c.textPrimary, fontSize: 15, height: 1.5)),
          const SizedBox(height: 24),
          PrimaryActionButton(
            label: s.interested,
            icon: Icons.check_rounded,
            onPressed: () async {
              final ok = await TasklyScope.perform(
                context, () => ctrl.swipeJob(interested: true, selectedJob: activeJob),
              );
              if (ok && context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

/// Screen 08: Worker Profile Setup (Matches Hamna's Page 8 with category chips & custom skill entry)
class WorkerProfileSetupScreen extends StatefulWidget {
  const WorkerProfileSetupScreen({super.key});

  @override
  State<WorkerProfileSetupScreen> createState() => _WorkerProfileSetupScreenState();
}

class _WorkerProfileSetupScreenState extends State<WorkerProfileSetupScreen> {
  final _nameCtrl = TextEditingController(text: 'علی احمد');
  final _phoneCtrl = TextEditingController(text: '+92 300 1234567');
  final _customSkillCtrl = TextEditingController();
  ServiceCategory _selectedCategory = ServiceCategory.electrical;
  final List<String> _skills = ['Wiring', 'Switch Repair', 'ٹائل'];
  int _experienceYears = 3;
  bool _available = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _customSkillCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = TasklyScope.of(context);
    final c = TasklyColors.of(context);
    final s = ctrl.strings;

    return Scaffold(
      appBar: AppBar(title: Text(s.t('اپنی پروفائل بنائیں', 'Worker Profile Setup'))),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          ImagePickerTile(
            label: s.t('تصویر لگائیں (اختیاری)', 'Add photo (optional)'),
            onTap: () {},
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nameCtrl,
            decoration: InputDecoration(
              labelText: s.t('نام', 'Full Name'),
              suffixIcon: VoiceInputButton(onPressed: () {}),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: s.t('موبائل نمبر', 'Phone Number')),
          ),
          const SizedBox(height: 14),
          Text(s.t('آپ کیا کام کرتے ہیں؟', 'What work do you do?'),
              style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: ServiceCategory.values.map((cat) {
              final active = _selectedCategory == cat;
              return ChoiceChip(
                label: Text(cat.label(ctrl.isUrdu)),
                selected: active,
                selectedColor: c.primaryAction,
                labelStyle: TextStyle(color: active ? Colors.white : c.textPrimary, fontWeight: FontWeight.w700),
                onSelected: (_) => setState(() => _selectedCategory = cat),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Card(
            color: c.cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: c.primaryAction),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.t('اپنا کام لکھیں', 'Add Custom Skill'), style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _customSkillCtrl,
                    decoration: InputDecoration(
                      hintText: s.t('مثلاً: ٹائل لگانا', 'e.g. Tile fitting'),
                      suffixIcon: VoiceInputButton(onPressed: () {}),
                    ),
                  ),
                  const SizedBox(height: 10),
                  PrimaryActionButton(
                    label: s.t('+ شامل کریں', '+ Add Skill'),
                    onPressed: () {
                      final text = _customSkillCtrl.text.trim();
                      if (text.isNotEmpty) {
                        setState(() {
                          _skills.add(text);
                          _customSkillCtrl.clear();
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _skills
                        .map((sk) => Chip(
                              label: Text(sk),
                              onDeleted: () => setState(() => _skills.remove(sk)),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: c.cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: c.cardBorder),
            ),
            child: ListTile(
              title: Text(s.t('تجربہ', 'Experience'), style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w700)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () => setState(() => _experienceYears = (_experienceYears - 1).clamp(0, 50)),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$_experienceYears ${s.t('سال', 'yrs')}', style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w800)),
                  IconButton(
                    onPressed: () => setState(() => _experienceYears++),
                    icon: Icon(Icons.add_circle, color: c.primaryAction),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            color: c.cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: c.cardBorder),
            ),
            child: SwitchListTile(
              title: Text(s.t('کام کے لیے دستیاب', 'Available for work'), style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w700)),
              value: _available,
              activeColor: c.primaryAction,
              onChanged: (v) => setState(() => _available = v),
            ),
          ),
          const SizedBox(height: 10),
          Center(child: Text(s.noCvRequired, style: TextStyle(color: c.textSecondary, fontSize: 12))),
          const SizedBox(height: 12),
          PrimaryActionButton(
            label: s.saveProfile,
            icon: Icons.check_rounded,
            onPressed: () async {
              final ok = await TasklyScope.perform(context, () => ctrl.saveWorkerProfile(
                name: _nameCtrl.text,
                category: _selectedCategory,
                skills: _skills,
                years: _experienceYears,
                available: _available,
              ));
              if (ok && context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
