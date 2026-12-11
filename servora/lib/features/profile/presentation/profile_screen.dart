import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/domain/app_user.dart';
import '../../auth/presentation/providers/auth_providers.dart';

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

/// Customer profile: personal info, saved addresses, bookings, payments,
/// favourites, reviews, notifications, help, legal, logout.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Header(user: user),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                _menuTile(context, Icons.edit_outlined, 'Edit profile',
                    () => _editProfile(context, ref, user)),
                const Divider(height: 1, indent: 56),
                _menuTile(context, Icons.location_on_outlined,
                    'Saved addresses', () => context.push('/addresses')),
                const Divider(height: 1, indent: 56),
                _menuTile(context, Icons.calendar_month_outlined,
                    'My bookings', () => context.go('/bookings')),
                const Divider(height: 1, indent: 56),
                _menuTile(context, Icons.receipt_long_outlined,
                    'Payment history', () => context.push('/payments')),
                const Divider(height: 1, indent: 56),
                _menuTile(context, Icons.favorite_outline_rounded,
                    'Favourite services', () => context.push('/favourites')),
                const Divider(height: 1, indent: 56),
                _menuTile(context, Icons.star_outline_rounded,
                    'My reviews', () => context.push('/reviews')),
                const Divider(height: 1, indent: 56),
                _menuTile(context, Icons.notifications_outlined,
                    'Notification settings', () => context.push('/notifications')),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    themeMode == ThemeMode.dark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                  ),
                  title: const Text('Appearance'),
                  trailing: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_rounded, size: 18)),
                      ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_rounded, size: 18)),
                      ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.settings_suggest_rounded, size: 18)),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (s) => ref
                        .read(themeModeProvider.notifier)
                        .state = s.first,
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 56),
                _menuTile(context, Icons.help_outline_rounded,
                    'Help & support', () => context.push('/help')),
                const Divider(height: 1, indent: 56),
                _menuTile(context, Icons.logout_rounded, 'Log out',
                    () => ref.read(authStateProvider.notifier).logout(),
                    color: Colors.red),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuTile(BuildContext context, IconData icon, String title,
      VoidCallback onTap,
      {Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title,
          style: TextStyle(color: color)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }

  Future<void> _editProfile(
      BuildContext context, WidgetRef ref, AppUser? user) async {
    final nameCtrl = TextEditingController(text: user?.name ?? '');
    final emailCtrl = TextEditingController(text: user?.email ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save')),
        ],
      ),
    );
    if (saved == true && context.mounted) {
      await ref.read(authStateProvider.notifier).updateProfile(
            name: nameCtrl.text.trim().isEmpty ? null : nameCtrl.text.trim(),
            email:
                emailCtrl.text.trim().isEmpty ? null : emailCtrl.text.trim(),
          );
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.user});
  final AppUser? user;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundImage: user?.avatarUrl != null
                  ? NetworkImage(user!.avatarUrl!)
                  : null,
              backgroundColor: Theme.of(context)
                  .colorScheme
                  .primary
                  .withValues(alpha: 0.12),
              child: user?.avatarUrl == null
                  ? Text(
                      (user?.name?.isNotEmpty == true
                              ? user!.name![0]
                              : user?.phone.substring(0, 1) ?? '?')
                          .toUpperCase(),
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.primary),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user?.name ?? 'Customer',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700)),
                  if (user?.phone != null)
                    Text(user!.phone,
                        style: Theme.of(context).textTheme.bodySmall),
                  if (user?.email != null)
                    Text(user!.email!,
                        style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
