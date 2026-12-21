import 'package:flutter/material.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../models/taskly_models.dart';
import '../../services/app_controller.dart';
import '../../shared/widgets/taskly_widgets.dart';

/// Member 3 (Ali) — Screens 21–22 (Shared Communication & Account Settings)

/// Screen 21: Chat & Notifications
class ChatNotificationsScreen extends StatefulWidget {
  const ChatNotificationsScreen({super.key});

  @override
  State<ChatNotificationsScreen> createState() => _ChatNotificationsScreenState();
}

class _ChatNotificationsScreenState extends State<ChatNotificationsScreen> {
  bool _showChat = true;
  final _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = TasklyScope.of(context);
    final c = TasklyColors.of(context);
    final s = ctrl.strings;

    return Scaffold(
      appBar: AppBar(title: Text(s.chatAndNotifications)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: c.cardBg,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: c.cardBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _tabPill(
                      label: 'Chat',
                      active: _showChat,
                      onTap: () => setState(() => _showChat = true),
                    ),
                  ),
                  Expanded(
                    child: _tabPill(
                      label: 'Notifications (${ctrl.unreadNotificationCount})',
                      active: !_showChat,
                      onTap: () => setState(() => _showChat = false),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_showChat) ...[
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: c.infoBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.infoBorder),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: c.primaryAction,
                    child: const Text('A', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Ali Ahmed • Electrical Repair',
                      style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                  Icon(Icons.verified_user_outlined, size: 16, color: c.accentTeal),
                  const SizedBox(width: 4),
                  Text('Active', style: TextStyle(color: c.accentTeal, fontSize: 11, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: ctrl.messages.length,
                itemBuilder: (_, idx) {
                  final m = ctrl.messages[idx];
                  return Align(
                    alignment: m.isMe ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      constraints: const BoxConstraints(maxWidth: 280),
                      decoration: BoxDecoration(
                        color: m.isMe ? c.primaryAction : c.cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: m.isMe ? null : Border.all(color: c.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(m.body, style: TextStyle(color: m.isMe ? Colors.white : c.textPrimary, fontSize: 14)),
                          const SizedBox(height: 4),
                          Text(m.timeLabel, style: TextStyle(color: m.isMe ? Colors.white70 : c.textSecondary, fontSize: 10)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              color: c.cardBg,
              child: Row(
                children: [
                  IconButton(onPressed: () {}, icon: Icon(Icons.image_outlined, color: c.textSecondary)),
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: c.primaryAction,
                    child: IconButton(
                      onPressed: () async {
                        final ok = await TasklyScope.perform(
                          context, () => ctrl.sendMessage(_msgCtrl.text),
                        );
                        if (ok && context.mounted) _msgCtrl.clear();
                      },
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),
          ] else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: ctrl.notifications.length,
                itemBuilder: (_, idx) {
                  final item = ctrl.notifications[idx];
                  return NotificationTile(
                    item: item,
                    onMarkRead: () => TasklyScope.perform(context, () => ctrl.markNotificationRead(item.id)),
                  );
                },
              ),
            ),
        ],
      ),
      bottomNavigationBar: TasklyBottomNavBar(
        currentIndex: 2,
        isWorker: ctrl.role == UserRole.provider,
        onTap: (i) {
          if (i == 0) {
            Navigator.pushNamed(context, ctrl.role == UserRole.provider ? AppRoutes.workerHome : AppRoutes.customerHome);
          } else if (i == 1) {
            Navigator.pushNamed(context, ctrl.role == UserRole.provider ? AppRoutes.workerRequests : AppRoutes.myJobs);
          } else if (i == 3) {
            Navigator.pushNamed(context, AppRoutes.profileSettings);
          }
        },
      ),
    );
  }

  Widget _tabPill({required String label, required bool active, required VoidCallback onTap}) {
    final c = TasklyColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? c.primaryAction : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(
          label,
          style: TextStyle(color: active ? Colors.white : c.textPrimary, fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ),
    );
  }
}

/// Screen 22: Profile & Settings
class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = TasklyScope.of(context);
    final c = TasklyColors.of(context);
    final s = ctrl.strings;
    final isWorker = ctrl.role == UserRole.provider;

    return Scaffold(
      appBar: AppBar(title: Text(s.profileAndSettings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: c.cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: c.cardBorder),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: c.secondarySurface.withAlpha(64),
                    child: Icon(Icons.person_outline, size: 32, color: c.textPrimary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isWorker ? 'Ali Ahmed' : 'Ayesha K.',
                          style: TextStyle(color: c.textPrimary, fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '${isWorker ? 'Worker' : 'Customer'} • G-11 Islamabad',
                          style: TextStyle(color: c.textSecondary, fontSize: 13),
                        ),
                        Text(ctrl.phoneNumber, style: TextStyle(color: c.textSecondary, fontSize: 12)),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => Navigator.pushNamed(context, AppRoutes.workerProfileSetup),
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          label: Text(s.editProfile),
                        ),
                      ],
                    ),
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
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.language_rounded, color: c.accentTeal),
                  const SizedBox(width: 12),
                  Expanded(child: Text('Language / زبان', style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w700))),
                  const AppLanguageSwitcher(compact: false),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            color: c.cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: c.cardBorder),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.swap_horiz_rounded, color: c.accentTeal),
                  title: Text(
                    isWorker ? 'Switch to Customer Mode' : 'Switch to Worker Mode',
                    style: TextStyle(color: c.textPrimary, fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded, color: c.textSecondary),
                  onTap: () async {
                    final next = isWorker ? UserRole.client : UserRole.provider;
                    final ok = await TasklyScope.perform(context, () => ctrl.setRole(next));
                    if (!ok || !context.mounted) return;
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      next == UserRole.provider ? AppRoutes.workerHome : AppRoutes.customerHome,
                      (_) => false,
                    );
                  },
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.palette_outlined, color: c.accentTeal, size: 22),
                          const SizedBox(width: 14),
                          Text(
                            ctrl.isUrdu ? 'ایپ تھیم (ٹیم ڈیزائن)' : 'App Theme (Unified Team Palettes)',
                            style: TextStyle(color: c.textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: TasklyThemePreset.values.map((preset) {
                          final active = ctrl.themePreset == preset;
                          return ChoiceChip(
                            label: Text(preset.label(ctrl.isUrdu)),
                            selected: active,
                            selectedColor: c.primaryAction,
                            labelStyle: TextStyle(
                              color: active ? Colors.white : c.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                            onSelected: (_) => ctrl.setThemePreset(preset),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: Icon(Icons.notifications_none_rounded, color: c.accentTeal),
                  title: Text('Notifications', style: TextStyle(color: c.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
                  value: ctrl.notificationsEnabled,
                  activeColor: c.primaryAction,
                  onChanged: ctrl.setNotificationsEnabled,
                ),
                const Divider(height: 1),
                _navTile(context, Icons.shield_outlined, 'Privacy & Security'),
                const Divider(height: 1),
                _navTile(context, Icons.help_outline_rounded, 'Help & Support'),
                const Divider(height: 1),
                _navTile(context, Icons.info_outline_rounded, 'About Taskly'),
                const Divider(height: 1),
                _navTile(context, Icons.description_outlined, 'Terms & Privacy'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PrimaryActionButton(
            label: s.logout,
            outlined: true,
            onPressed: () => Navigator.pushNamedAndRemoveUntil(context, AppRoutes.roleSelection, (_) => false),
          ),
          const SizedBox(height: 10),
          PrimaryActionButton(
            label: s.deleteAccount,
            outlined: true,
            danger: true,
            onPressed: () async {
              await showTasklyConfirmationDialog(
                context,
                title: s.deleteAccount,
                message: 'Are you sure you want to delete your Taskly account?',
                confirmLabel: s.deleteAccount,
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: TasklyBottomNavBar(
        currentIndex: 3,
        isWorker: isWorker,
        onTap: (i) {
          if (i == 0) {
            Navigator.pushNamed(context, isWorker ? AppRoutes.workerHome : AppRoutes.customerHome);
          } else if (i == 1) {
            Navigator.pushNamed(context, isWorker ? AppRoutes.workerRequests : AppRoutes.myJobs);
          } else if (i == 2) {
            Navigator.pushNamed(context, AppRoutes.chatNotifications);
          }
        },
      ),
    );
  }

  Widget _navTile(BuildContext context, IconData icon, String title) {
    final c = TasklyColors.of(context);
    return ListTile(
      leading: Icon(icon, color: c.accentTeal),
      title: Text(title, style: TextStyle(color: c.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
      trailing: Icon(Icons.chevron_right_rounded, color: c.textSecondary),
      onTap: () {},
    );
  }
}
