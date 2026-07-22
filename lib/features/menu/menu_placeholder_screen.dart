import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../services/profile_service.dart';

/// Body of the Menu tab: profile header plus direct navigation, so the tab is
/// useful on its own (the quadrant panel remains as the fast overlay).
class MenuPlaceholderScreen extends StatefulWidget {
  const MenuPlaceholderScreen({super.key});

  @override
  State<MenuPlaceholderScreen> createState() => _MenuPlaceholderScreenState();
}

class _MenuPlaceholderScreenState extends State<MenuPlaceholderScreen> {
  ProfileData? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final p = await ProfileService.instance.getProfile();
    if (mounted) setState(() => _profile = p);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final name = _profile?.name.trim().isNotEmpty == true
        ? _profile!.name
        : 'Advocate';

    final items = <_MenuEntry>[
      const _MenuEntry('Profile', Icons.person_outline_rounded, '/profile'),
      const _MenuEntry('Court Sync', Icons.cloud_sync_outlined, '/court-sync'),
      const _MenuEntry(
        'Courts Manager',
        Icons.account_balance_outlined,
        '/courts',
      ),
      const _MenuEntry('Settings', Icons.settings_outlined, '/settings'),
      const _MenuEntry('FAQs', Icons.help_outline_rounded, '/faqs'),
      const _MenuEntry('About', Icons.info_outline_rounded, '/about'),
      const _MenuEntry('Send Feedback', Icons.feedback_outlined, '/feedback'),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => context.push('/profile'),
              child: Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: cs.primaryContainer,
                        child: Icon(
                          Icons.person_rounded,
                          color: cs.onPrimaryContainer,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (_profile?.barNumber.trim().isNotEmpty == true)
                              Text(
                                'Bar No: ${_profile!.barNumber}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: cs.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ...items.map(
              (e) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(e.icon, color: cs.primary),
                  title: Text(e.label),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: cs.onSurfaceVariant,
                  ),
                  onTap: () => context.push(e.route),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuEntry {
  const _MenuEntry(this.label, this.icon, this.route);
  final String label;
  final IconData icon;
  final String route;
}
