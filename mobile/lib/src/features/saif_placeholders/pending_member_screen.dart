import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/taskly_widgets.dart';

/// Member 2 (Saif) — Screens 09–16 Placeholders.
/// Intentionally kept as clean route stubs until Saif shares his finalized
/// screen designs (no speculative UI hallucination).
class PendingMemberScreen extends StatelessWidget {
  const PendingMemberScreen({
    super.key,
    required this.screenNumber,
    required this.screenTitle,
  });

  final int screenNumber;
  final String screenTitle;

  @override
  Widget build(BuildContext context) {
    final c = TasklyColors.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('$screenNumber. $screenTitle')),
      body: EmptyStatePanel(
        icon: Icons.design_services_outlined,
        title: 'Screen $screenNumber: $screenTitle',
        subtitle:
            'Owned by Member 2 (Saif). Route and repository hooks are wired — awaiting Saif\'s screen designs before building the final UI.',
        actionLabel: 'Back',
        onAction: () => Navigator.maybePop(context),
      ),
      backgroundColor: c.scaffoldBg,
    );
  }
}
