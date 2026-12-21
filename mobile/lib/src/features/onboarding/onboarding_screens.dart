import 'package:flutter/material.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../models/taskly_models.dart';
import '../../services/app_controller.dart';
import '../../shared/widgets/taskly_widgets.dart';

/// Member 1 (Hamna) — Screens 01–04
/// Faithfully implements Taskly – Screens 01–08.pdf:
/// 01 Splash, 02 Language Selection, 03 Role Selection, 04 Simple Phone Entry.

/// Screen 01: Splash Screen
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.languageSelection);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    final ctrl = TasklyScope.of(context);
    final s = ctrl.strings;

    return Scaffold(
      backgroundColor: c.headerBg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: c.primaryAction,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: c.primaryAction.withAlpha(90),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.handyman_rounded,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  s.appName,
                  style: TextStyle(
                    color: c.headerFg,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.tagline,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: c.headerFg.withAlpha(200),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 36),
                SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.6,
                    valueColor: AlwaysStoppedAnimation<Color>(c.primaryAction),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Screen 02: Language Selection Screen
class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    final ctrl = TasklyScope.of(context);
    final s = ctrl.strings;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              Center(
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: c.primaryAction.withAlpha(28),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(Icons.translate_rounded, color: c.primaryAction, size: 34),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'اپنی زبان چنیں',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose your preferred language',
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textSecondary, fontSize: 15),
              ),
              const SizedBox(height: 32),
              _ChoiceTile(
                title: 'اردو (Urdu)',
                subtitle: 'آسان اردو انٹرفیس (RTL)',
                icon: Icons.language_rounded,
                selected: ctrl.isUrdu,
                onTap: () => ctrl.setLanguage(true),
              ),
              const SizedBox(height: 14),
              _ChoiceTile(
                title: 'English',
                subtitle: 'Clean English interface (LTR)',
                icon: Icons.abc_rounded,
                selected: !ctrl.isUrdu,
                onTap: () => ctrl.setLanguage(false),
              ),
              const SizedBox(height: 24),
              Text(
                ctrl.isUrdu ? 'ایپ تھیم چنیں' : 'Choose App Theme',
                style: TextStyle(
                  color: c.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: TasklyThemePreset.values.map((preset) {
                  final active = ctrl.themePreset == preset;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: InkWell(
                        onTap: () => ctrl.setThemePreset(preset),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                          decoration: BoxDecoration(
                            color: active ? c.primaryAction : c.cardBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: active ? c.primaryAction : c.cardBorder,
                            ),
                          ),
                          child: Text(
                            preset.label(ctrl.isUrdu),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: active ? c.primaryActionFg : c.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const Spacer(),
              PrimaryActionButton(
                label: s.continueLabel,
                icon: Icons.arrow_forward_rounded,
                onPressed: () => Navigator.pushNamed(context, AppRoutes.roleSelection),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Screen 03: Role Selection Screen
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    final ctrl = TasklyScope.of(context);
    final s = ctrl.strings;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.whoAreYou),
        actions: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Center(child: AppLanguageSwitcher()),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.whoAreYou,
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                ctrl.isUrdu
                    ? 'آپ بعد میں سیٹنگز سے کسی بھی وقت اپنا کردار بدل سکتے ہیں۔'
                    : 'You can switch between Customer and Worker anytime from Settings.',
                style: TextStyle(color: c.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 24),
              _ChoiceTile(
                title: s.needWorkDone,
                subtitle: ctrl.isUrdu
                    ? 'کام پوسٹ کریں، قریبی تصدیق شدہ کاریگر دیکھیں اور منتخب کریں'
                    : 'Post a job, review nearby verified workers, and hire with confidence',
                icon: Icons.home_repair_service_rounded,
                selected: ctrl.role == UserRole.client,
                onTap: () => ctrl.setRole(UserRole.client),
              ),
              const SizedBox(height: 16),
              _ChoiceTile(
                title: s.lookingForWork,
                subtitle: ctrl.isUrdu
                    ? 'قریبی کام دیکھیں، سوائپ کریں اور براہ راست آرڈر حاصل کریں'
                    : 'Browse nearby jobs, express interest, and manage active work',
                icon: Icons.engineering_rounded,
                selected: ctrl.role == UserRole.provider,
                onTap: () => ctrl.setRole(UserRole.provider),
              ),
              const Spacer(),
              PrimaryActionButton(
                label: s.continueLabel,
                icon: Icons.arrow_forward_rounded,
                onPressed: () => Navigator.pushNamed(context, AppRoutes.phoneEntry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Screen 04: Simple Phone Entry + 4-digit OTP Screen
class PhoneEntryScreen extends StatefulWidget {
  const PhoneEntryScreen({super.key});

  @override
  State<PhoneEntryScreen> createState() => _PhoneEntryScreenState();
}

class _PhoneEntryScreenState extends State<PhoneEntryScreen> {
  final TextEditingController _phoneCtrl = TextEditingController(text: '300 5550189');
  final TextEditingController _otpCtrl = TextEditingController(text: '4829');
  bool _codeSent = false;
  bool _busy = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  String get _phone => '+92 ${_phoneCtrl.text.trim()}';

  Future<void> _completeLogin(TasklyController ctrl) async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await TasklyScope.perform(
      context, () => ctrl.signIn(_phone, _otpCtrl.text.trim()),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    final target = ctrl.role == UserRole.provider
        ? AppRoutes.workerHome
        : AppRoutes.customerHome;
    Navigator.pushNamedAndRemoveUntil(context, target, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    final ctrl = TasklyScope.of(context);
    final s = ctrl.strings;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.enterPhone),
        actions: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Center(child: AppLanguageSwitcher()),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.enterPhone,
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.infoBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.infoBorder),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline_rounded, color: c.accentTeal, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s.phoneSafeNote,
                        style: TextStyle(color: c.textPrimary, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  prefixText: '+92  ',
                  prefixStyle: TextStyle(
                    color: c.primaryAction,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                  hintText: '300 1234567',
                ),
              ),
              if (_codeSent) ...[
                const SizedBox(height: 20),
                Text(
                  s.otpHint,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _otpCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 12,
                  ),
                  decoration: const InputDecoration(counterText: ''),
                ),
              ],
              const Spacer(),
              PrimaryActionButton(
                label: _codeSent
                    ? s.continueLabel
                    : (ctrl.isUrdu ? 'کوڈ حاصل کریں' : 'Send Verification Code'),
                icon: _codeSent ? Icons.check_circle_outline : Icons.sms_outlined,
                onPressed: _busy ? null : () async {
                  if (!_codeSent) {
                    setState(() => _busy = true);
                    final ok = await TasklyScope.perform(
                      context, () => ctrl.requestLoginCode(_phone),
                    );
                    if (!mounted) return;
                    setState(() {
                      _busy = false;
                      _codeSent = ok;
                      if (ok && ctrl.isLive) _otpCtrl.text = '1234';
                    });
                  } else {
                    await _completeLogin(ctrl);
                  }
                },
              ),
              const SizedBox(height: 10),
              if (!ctrl.isLive) TextButton(
                onPressed: () => _completeLogin(ctrl),
                child: Text(
                  ctrl.isUrdu
                      ? 'ڈیمو کے طور پر فوراً داخل ہوں'
                      : 'Skip OTP for Live Demo',
                  style: TextStyle(
                    color: c.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: selected ? c.primaryAction.withAlpha(24) : c.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? c.primaryAction : c.cardBorder,
            width: selected ? 2 : 1.2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: selected ? c.primaryAction : c.infoBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: selected ? Colors.white : c.accentTeal,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(color: c.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
              color: selected ? c.primaryAction : c.cardBorder,
            ),
          ],
        ),
      ),
    );
  }
}
