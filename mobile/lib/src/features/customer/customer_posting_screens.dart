import 'package:flutter/material.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../models/taskly_models.dart';
import '../../services/app_controller.dart';
import '../../shared/widgets/taskly_widgets.dart';

/// Member 2 (Saif) — Screens 13–16b (Customer Home & Job Posting Flow)
/// Preserves Saif's category photography (`assets/images/*.jpg`), quick-title
/// chips, Islamabad sector pills, budget presets, preview card, and #TSK-XXXX
/// published confirmation — unified with the Tri-Taste Theme Engine.

/// Screen 13: Customer Home
class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    final ctrl = TasklyScope.of(context);
    final s = ctrl.strings;

    final categories = ServiceCategory.values.where((cat) {
      if (_search.trim().isEmpty) return true;
      final q = _search.toLowerCase();
      return cat.labelEn.toLowerCase().contains(q) ||
          cat.labelUr.contains(_search) ||
          cat.subtitleEn.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            ClipOval(
              child: Image.asset(
                'assets/images/avatar.jpg',
                width: 34,
                height: 34,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => CircleAvatar(
                  radius: 17,
                  backgroundColor: c.primaryAction,
                  child: const Text('A', style: TextStyle(color: Colors.white)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ctrl.isUrdu ? 'خوش آمدید، عائشہ' : 'Hello, Ayesha',
                    style: TextStyle(
                      color: c.headerFg,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    ctrl.isUrdu ? 'اسلام آباد، پاکستان' : 'Islamabad, Pakistan',
                    style: TextStyle(
                      color: c.headerFg.withAlpha(190),
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          const Center(child: AppLanguageSwitcher()),
          IconButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.chatNotifications),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_none_rounded),
                if (ctrl.unreadNotificationCount > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: c.primaryAction,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${ctrl.unreadNotificationCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
        children: [
          TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.search_rounded, color: c.textSecondary),
              hintText: ctrl.isUrdu
                  ? 'الیکٹریشن، پلمبر، اے سی تلاش کریں...'
                  : 'Search electrician, plumber, AC...',
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: c.headerBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: c.cardBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: c.primaryAction,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          ctrl.isUrdu ? 'تصدیق شدہ کاریگر' : 'VERIFIED PROS',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        ctrl.isUrdu
                            ? 'گھر کا کوئی بھی کام منٹوں میں پوسٹ کریں'
                            : 'Post any home service job in 60 seconds',
                        style: TextStyle(
                          color: c.headerFg,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.selectCategory),
                        icon: const Icon(Icons.add_circle_outline, size: 18),
                        label: Text(s.postAJob),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.primaryAction,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    'assets/images/electrician.jpg',
                    width: 88,
                    height: 108,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 88,
                      height: 108,
                      color: c.secondarySurface,
                      child: const Icon(Icons.handyman, color: Colors.white, size: 36),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                ctrl.isUrdu ? 'مقبول سروسز' : 'Popular Services',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.selectCategory),
                child: Text(
                  ctrl.isUrdu ? 'سب دیکھیں' : 'See All',
                  style: TextStyle(
                    color: c.primaryAction,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.86,
            ),
            itemCount: categories.length,
            itemBuilder: (_, i) {
              final cat = categories[i];
              return InkWell(
                onTap: () {
                  ctrl.selectCategoryForPost(cat);
                  Navigator.pushNamed(context, AppRoutes.postJob);
                },
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  decoration: BoxDecoration(
                    color: c.cardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: c.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(17),
                              ),
                              child: Image.asset(
                                cat.imageAsset,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: c.infoBg,
                                  child: Icon(cat.icon, color: c.accentTeal, size: 36),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 8,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: c.headerBg.withAlpha(220),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  cat.badge,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cat.label(ctrl.isUrdu),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: c.textPrimary,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              cat.subtitle(ctrl.isUrdu),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: c.textSecondary, fontSize: 11.5),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text(
                                  'Rs. ${cat.startingRatePkr}+',
                                  style: TextStyle(
                                    color: c.primaryAction,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.5,
                                  ),
                                ),
                                const Spacer(),
                                Icon(Icons.star_rounded, size: 14, color: c.starGold),
                                Text(
                                  cat.avgRating.toStringAsFixed(1),
                                  style: TextStyle(
                                    color: c.textSecondary,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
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
            },
          ),
        ],
      ),
      bottomNavigationBar: TasklyBottomNavBar(
        currentIndex: 0,
        isWorker: false,
        onTap: (i) {
          if (i == 1) Navigator.pushNamed(context, AppRoutes.myJobs);
          if (i == 2) Navigator.pushNamed(context, AppRoutes.chatNotifications);
          if (i == 3) Navigator.pushNamed(context, AppRoutes.profileSettings);
        },
      ),
    );
  }
}

/// Screen 14: Select Service Category
class SelectCategoryScreen extends StatefulWidget {
  const SelectCategoryScreen({super.key});

  @override
  State<SelectCategoryScreen> createState() => _SelectCategoryScreenState();
}

class _SelectCategoryScreenState extends State<SelectCategoryScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    final ctrl = TasklyScope.of(context);
    final s = ctrl.strings;

    final list = ServiceCategory.values.where((cat) {
      if (_query.trim().isEmpty) return true;
      final q = _query.toLowerCase();
      return cat.labelEn.toLowerCase().contains(q) ||
          cat.labelUr.contains(_query) ||
          cat.subtitleEn.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(s.selectCategory)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search_rounded, color: c.textSecondary),
                hintText: ctrl.isUrdu ? 'کیٹیگری تلاش کریں...' : 'Search category...',
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final cat = list[i];
                final selected = ctrl.selectedPostCategory == cat;
                return InkWell(
                  onTap: () => ctrl.selectCategoryForPost(cat),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: selected ? c.primaryAction.withAlpha(24) : c.cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected ? c.primaryAction : c.cardBorder,
                        width: selected ? 2 : 1.1,
                      ),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            cat.imageAsset,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 60,
                              height: 60,
                              color: c.infoBg,
                              child: Icon(cat.icon, color: c.accentTeal),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cat.label(ctrl.isUrdu),
                                style: TextStyle(
                                  color: c.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15.5,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${cat.subtitle(ctrl.isUrdu)} • Rs. ${cat.startingRatePkr}+',
                                style: TextStyle(color: c.textSecondary, fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          selected
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked,
                          color: selected ? c.primaryAction : c.cardBorder,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: PrimaryActionButton(
                label: s.continueLabel,
                icon: Icons.arrow_forward_rounded,
                onPressed: () => Navigator.pushNamed(context, AppRoutes.postJob),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Screen 15: Post a Job
class PostJobScreen extends StatefulWidget {
  const PostJobScreen({super.key});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _areaCtrl;
  bool _initialized = false;

  static const _zones = ['G-11 Markaz, Islamabad', 'F-10/3, Islamabad', 'E-11/2, Islamabad'];
  static const _budgets = [1500, 2500, 4000];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final ctrl = TasklyScope.of(context);
      _titleCtrl = TextEditingController(text: ctrl.draftTitle);
      _descCtrl = TextEditingController(text: ctrl.draftDescription);
      _areaCtrl = TextEditingController(text: ctrl.draftArea);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _areaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    final ctrl = TasklyScope.of(context);
    final s = ctrl.strings;
    final cat = ctrl.selectedPostCategory;

    return Scaffold(
      appBar: AppBar(title: Text(s.postAJob)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InkWell(
            onTap: () => Navigator.pushNamed(context, AppRoutes.selectCategory),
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
                  Icon(cat.icon, color: c.primaryAction),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      cat.label(ctrl.isUrdu),
                      style: TextStyle(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  Text(
                    ctrl.isUrdu ? 'تبدیل کریں' : 'Change',
                    style: TextStyle(
                      color: c.primaryAction,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            ctrl.isUrdu ? 'کام کا عنوان' : 'Job Title',
            style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _titleCtrl,
            onChanged: (v) => ctrl.updateJobDraft(title: v),
            decoration: InputDecoration(
              hintText: ctrl.isUrdu
                  ? 'مثلاً کچن سوئچ کی مرمت'
                  : 'e.g., Kitchen Switch Repair',
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: cat.quickTitles.map((qt) {
              return ActionChip(
                label: Text(qt, style: const TextStyle(fontSize: 12)),
                onPressed: () {
                  _titleCtrl.text = qt;
                  ctrl.updateJobDraft(title: qt);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                ctrl.isUrdu ? 'کام کی تفصیل' : 'Job Description',
                style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              VoiceInputButton(
                onPressed: () {
                  final sample = ctrl.isUrdu
                      ? 'کچن کے 3 سوئچ تبدیل کروانے ہیں اور بریکر چیک کروانا ہے۔'
                      : 'Need 3 kitchen switches replaced and main breaker checked.';
                  _descCtrl.text = sample;
                  ctrl.updateJobDraft(description: sample);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ctrl.isUrdu
                            ? 'وائس نوٹ متن میں شامل کر دیا گیا۔'
                            : 'Voice dictation added to description.',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _descCtrl,
            maxLines: 3,
            onChanged: (v) => ctrl.updateJobDraft(description: v),
            decoration: InputDecoration(
              hintText: ctrl.isUrdu
                  ? 'مسئلے کی مختصر تفصیل لکھیں یا بولیں...'
                  : 'Describe what needs to be fixed...',
            ),
          ),
          const SizedBox(height: 16),
          Text(
            ctrl.isUrdu
                ? 'قریبی علاقہ (مکمل پتہ خفیہ رہے گا)'
                : 'Approximate Area (Exact address stays private)',
            style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _areaCtrl,
            onChanged: (v) => ctrl.updateJobDraft(area: v),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _zones.map((z) {
              final active = ctrl.draftArea == z;
              return ChoiceChip(
                label: Text(z.split(',').first),
                selected: active,
                selectedColor: c.primaryAction,
                labelStyle: TextStyle(
                  color: active ? Colors.white : c.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) {
                  _areaCtrl.text = z;
                  ctrl.updateJobDraft(area: z);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text(
            ctrl.isUrdu ? 'کب چاہیے؟' : 'When do you need it?',
            style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              ('Today', 'آج'),
              ('Tomorrow', 'کل'),
              ('Flexible', 'کوئی بھی وقت'),
            ].map((pair) {
              final active = ctrl.draftUrgencyEn == pair.$1;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Center(child: Text(ctrl.isUrdu ? pair.$2 : pair.$1)),
                    selected: active,
                    selectedColor: c.primaryAction,
                    labelStyle: TextStyle(
                      color: active ? Colors.white : c.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                    onSelected: (_) => ctrl.updateJobDraft(
                      urgencyEn: pair.$1,
                      urgencyUr: pair.$2,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text(
            ctrl.isUrdu ? 'متوقع بجٹ (PKR)' : 'Estimated Budget (PKR)',
            style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Row(
            children: _budgets.map((amt) {
              final active = ctrl.draftBudgetPkr == amt;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Center(child: Text('Rs. $amt')),
                    selected: active,
                    selectedColor: c.primaryAction,
                    labelStyle: TextStyle(
                      color: active ? Colors.white : c.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                    onSelected: (_) => ctrl.updateJobDraft(budgetPkr: amt),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          ImagePickerTile(
            label: ctrl.draftPhotoName == null
                ? (ctrl.isUrdu ? 'مسئلے کی تصویر شامل کریں (اختیاری)' : 'Add Issue Photo (Optional)')
                : '${ctrl.isUrdu ? 'تصویر منسلک:' : 'Attached:'} ${ctrl.draftPhotoName}',
            onTap: () => ctrl.updateJobDraft(photoName: 'issue_photo_01.jpg'),
          ),
          const SizedBox(height: 22),
          PrimaryActionButton(
            label: s.jobPreview,
            icon: Icons.visibility_outlined,
            onPressed: () {
              if (_titleCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ctrl.isUrdu
                          ? 'براہ کرم کام کا عنوان لکھیں۔'
                          : 'Please enter or pick a job title.',
                    ),
                  ),
                );
                return;
              }
              ctrl.updateJobDraft(
                title: _titleCtrl.text,
                description: _descCtrl.text,
                area: _areaCtrl.text,
              );
              Navigator.pushNamed(context, AppRoutes.jobPreview);
            },
          ),
        ],
      ),
    );
  }
}

/// Screen 16: Job Preview
class JobPreviewScreen extends StatelessWidget {
  const JobPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    final ctrl = TasklyScope.of(context);
    final s = ctrl.strings;
    final cat = ctrl.selectedPostCategory;

    return Scaffold(
      appBar: AppBar(title: Text(s.jobPreview)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            decoration: BoxDecoration(
              color: c.cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: c.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
                  child: Image.asset(
                    cat.imageAsset,
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 150,
                      color: c.infoBg,
                      child: Icon(cat.icon, size: 48, color: c.accentTeal),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cat.label(ctrl.isUrdu).toUpperCase(),
                        style: TextStyle(
                          color: c.primaryAction,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        ctrl.draftTitle.isEmpty
                            ? cat.quickTitles.first
                            : ctrl.draftTitle,
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        ctrl.draftDescription.isEmpty
                            ? (ctrl.isUrdu
                                ? 'تصدیق شدہ قریبی کاریگر درکار ہے۔'
                                : 'Looking for a verified nearby professional.')
                            : ctrl.draftDescription,
                        style: TextStyle(color: c.textSecondary, fontSize: 14),
                      ),
                      const SizedBox(height: 14),
                      ProfileInfoRow(
                        icon: Icons.location_on_outlined,
                        label: '${ctrl.isUrdu ? 'علاقہ' : 'Area'}: ${ctrl.draftArea}',
                      ),
                      ProfileInfoRow(
                        icon: Icons.schedule_rounded,
                        label: '${ctrl.isUrdu ? 'وقت' : 'When'}: ${ctrl.isUrdu ? ctrl.draftUrgencyUr : ctrl.draftUrgencyEn}',
                      ),
                      ProfileInfoRow(
                        icon: Icons.payments_outlined,
                        label: '${ctrl.isUrdu ? 'متوقع بجٹ' : 'Estimated Budget'}: Rs. ${ctrl.draftBudgetPkr}',
                        highlight: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.infoBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.infoBorder),
            ),
            child: Row(
              children: [
                Icon(Icons.shield_outlined, color: c.accentTeal),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s.privacyPhoneNote,
                    style: TextStyle(color: c.textPrimary, fontSize: 12.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(ctrl.isUrdu ? 'ترمیم کریں' : 'Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: PrimaryActionButton(
                  label: s.publishJob,
                  icon: Icons.publish_rounded,
                  onPressed: () async {
                    final ok = await TasklyScope.perform(context, () async {
                      await ctrl.publishDraftJob();
                    });
                    if (!ok || !context.mounted) return;
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.jobPublished,
                      (r) => r.isFirst,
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

/// Screen 16b: Job Published Confirmation (#TSK-XXXX)
class JobPublishedScreen extends StatelessWidget {
  const JobPublishedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    final ctrl = TasklyScope.of(context);
    final job = ctrl.lastPublishedJob;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(ctrl.isUrdu ? 'کام شائع ہوگیا' : 'Job Published'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.6, end: 1.0),
                duration: const Duration(milliseconds: 420),
                curve: Curves.elasticOut,
                builder: (_, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    color: c.primaryAction,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 52,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                ctrl.isUrdu ? 'آپ کا کام لائیو ہو گیا!' : 'Your job is now live!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              if (job != null) ...[
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: c.cardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: c.cardBorder),
                  ),
                  child: Column(
                    children: [
                      Text(
                        job.referenceCode,
                        style: TextStyle(
                          color: c.primaryAction,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        job.title(ctrl.isUrdu),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${job.approximateArea} • ${job.budgetLabel}',
                        style: TextStyle(color: c.textSecondary, fontSize: 13.5),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              PrimaryActionButton(
                label: ctrl.isUrdu ? 'میرے کام دیکھیں' : 'View My Jobs',
                icon: Icons.work_outline_rounded,
                onPressed: () {
                  ctrl.resetJobDraft();
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.myJobs,
                    (_) => false,
                  );
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  ctrl.resetJobDraft();
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.customerHome,
                    (_) => false,
                  );
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(ctrl.isUrdu ? 'ہوم پر واپس جائیں' : 'Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
