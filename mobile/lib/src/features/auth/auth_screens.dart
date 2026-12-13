import 'package:flutter/material.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../models/taskly_models.dart';
import '../../services/app_controller.dart';
import '../../shared/widgets/taskly_widgets.dart';

/// Member 1 (Hamna) — Screens 01–04
/// Faithfully implements Taskly – Screens 01–08.pdf (Obsidian/Deep Teal/Terracotta).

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
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.language);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 196,
                height: 196,
                decoration: BoxDecoration(color: c.cardBg, shape: BoxShape.circle),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(Icons.home_outlined, size: 88, color: c.textPrimary),
                    Positioned(
                      bottom: 58,
                      child: Icon(Icons.build_rounded, size: 34, color: c.primaryAction),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              Text(
                'ٹاسکلی',
                style: TextStyle(color: c.textPrimary, fontSize: 42, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Text(
                'قریبی ہنرمند، بھروسے کے ساتھ',
                style: TextStyle(color: c.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Text(
                'Taskly · Find. Connect. Get it done.',
                style: TextStyle(color: c.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 36),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _dot(c.secondarySurface),
                  const SizedBox(width: 8),
                  _dot(c.secondarySurface),
                  const SizedBox(width: 8),
                  _dot(c.primaryAction),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(Color color) => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

/// Screen 02: Language Selection
class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = TasklyScope.of(context);
    final c = TasklyColors.of(context);
    final s = ctrl.strings;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 28),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(color: c.secondarySurface, borderRadius: BorderRadius.circular(20)),
                child: Icon(Icons.language_rounded, size: 38, color: c.textPrimary),
              ),
              const SizedBox(height: 22),
              Text('اپنی زبان چنیں', style: TextStyle(color: c.textPrimary, fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text('Choose your language', style: TextStyle(color: c.textSecondary, fontSize: 14)),
              const SizedBox(height: 32),
              _LanguageOptionCard(
                badge: 'ا',
                title: 'اردو',
                subtitle: 'Urdu',
                selected: ctrl.isUrdu,
                onTap: () => ctrl.setLanguage(true),
              ),
              const SizedBox(height: 16),
              _LanguageOptionCard(
                badge: 'A',
                title: 'English',
                subtitle: 'انگریزی',
                selected: !ctrl.isUrdu,
                onTap: () => ctrl.setLanguage(false),
              ),
              const Spacer(),
              PrimaryActionButton(
                label: s.continueLabel,
                icon: Icons.chevron_right_rounded,
                onPressed: () => Navigator.pushNamed(context, AppRoutes.roleSelection),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  const _LanguageOptionCard({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String badge;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        decoration: BoxDecoration(
          color: c.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? c.primaryAction : c.cardBorder, width: selected ? 2 : 1),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: c.secondarySurface, borderRadius: BorderRadius.circular(14)),
              child: Text(badge, style: TextStyle(color: c.textPrimary, fontSize: 24, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: c.textPrimary, fontSize: 22, fontWeight: FontWeight.w800)),
                  Text(subtitle, style: TextStyle(color: c.textSecondary, fontSize: 13)),
                ],
              ),
            ),
            if (selected)
              CircleAvatar(
                radius: 16,
                backgroundColor: c.primaryAction,
                child: const Icon(Icons.check, size: 18, color: Colors.white),
              ),
          ],
        ),
      ),
    );
  }
}

/// Screen 03: Choose Your Role
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = TasklyScope.of(context);
    final c = TasklyColors.of(context);
    final s = ctrl.strings;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Text('آپ کون ہیں؟', style: TextStyle(color: c.textPrimary, fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text('Who are you?', style: TextStyle(color: c.textSecondary, fontSize: 14)),
              const SizedBox(height: 28),
              _RoleCard(
                icon: Icons.home_outlined,
                titleUr: 'مجھے کام کروانا ہے',
                titleEn: 'I need work done',
                selected: ctrl.role == UserRole.client,
                onTap: () => ctrl.setRole(UserRole.client),
              ),
              const SizedBox(height: 18),
              _RoleCard(
                icon: Icons.build_outlined,
                titleUr: 'مجھے کام چاہیے',
                titleEn: 'I am looking for work',
                selected: ctrl.role == UserRole.provider,
                onTap: () => ctrl.setRole(UserRole.provider),
              ),
              const Spacer(),
              PrimaryActionButton(
                label: s.continueLabel,
                icon: Icons.chevron_right_rounded,
                onPressed: () => Navigator.pushNamed(context, AppRoutes.phoneEntry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.titleUr,
    required this.titleEn,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String titleUr;
  final String titleEn;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        decoration: BoxDecoration(
          color: c.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? c.primaryAction : c.cardBorder, width: selected ? 2 : 1),
        ),
        child: Column(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: selected ? c.primaryAction : c.secondarySurface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, size: 36, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text(titleUr, style: TextStyle(color: c.textPrimary, fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(titleEn, style: TextStyle(color: c.textSecondary, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

/// Screen 04: Simple Phone Entry
class PhoneEntryScreen extends StatefulWidget {
  const PhoneEntryScreen({super.key});

  @override
  State<PhoneEntryScreen> createState() => _PhoneEntryScreenState();
}

class _PhoneEntryScreenState extends State<PhoneEntryScreen> {
  final _phoneCtrl = TextEditingController(text: '300 1234567');

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = TasklyScope.of(context);
    final c = TasklyColors.of(context);
    final s = ctrl.strings;

    return Scaffold(
      appBar: AppBar(title: Text(s.appName)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(color: c.secondarySurface, borderRadius: BorderRadius.circular(20)),
                child: Icon(Icons.phone_outlined, size: 34, color: c.textPrimary),
              ),
              const SizedBox(height: 20),
              Text('اپنا موبائل نمبر لکھیں', style: TextStyle(color: c.textPrimary, fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text('Enter your mobile number', style: TextStyle(color: c.textSecondary, fontSize: 14)),
              const SizedBox(height: 24),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: c.cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.cardBorder),
                    ),
                    child: Text('+92', style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w800, fontSize: 16)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      style: TextStyle(color: c.textPrimary, fontSize: 17, fontWeight: FontWeight.w700),
                      decoration: const InputDecoration(hintText: '3XX XXXXXXX'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              PrimaryActionButton(
                label: s.continueLabel,
                icon: Icons.chevron_right_rounded,
                onPressed: () {
                  ctrl.setPhoneNumber('+92 ${_phoneCtrl.text.trim()}');
                  final target = ctrl.role == UserRole.provider
                      ? AppRoutes.workerHome
                      : AppRoutes.myJobs;
                  Navigator.pushNamedAndRemoveUntil(context, target, (_) => false);
                },
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.verified_user_outlined, size: 18, color: c.accentTeal),
                  const SizedBox(width: 6),
                  Text(s.phoneSafeNote, style: TextStyle(color: c.textSecondary, fontSize: 13)),
                ],
              ),
              const SizedBox(height: 28),
              Text(s.otpHint, style: TextStyle(color: c.textSecondary, fontSize: 13)),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  4,
                  (_) => Container(
                    width: 62,
                    height: 62,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.cardBorder, width: 1.4),
                    ),
                    child: Text('•', style: TextStyle(color: c.textPrimary, fontSize: 28)),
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
