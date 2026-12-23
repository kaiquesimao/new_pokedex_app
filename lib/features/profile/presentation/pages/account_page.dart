import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/auth/presentation/widgets/auth_hub_action_frame.dart';
import 'package:pokedex_app/features/favorites/presentation/providers/favorites_provider.dart';
import 'package:pokedex_app/features/profile/presentation/widgets/delete_account_bottom_sheet.dart';
import 'package:pokedex_app/features/profile/presentation/widgets/logout_bottom_sheet.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/safe_page_body.dart';

class const AccountPage({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final displayName = auth.displayName ?? l10n.authDefaultTrainerName;
    final email = auth.email ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileAccountTitle)),
      body: SafePageBody.belowAppBar(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Material(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _AccountRow(
                    label: l10n.authNameLabel,
                    value: displayName,
                    onTap: auth.canEditCredentials
                        ? () => context.push('/profile/edit-name')
                        : null,
                    showChevron: auth.canEditCredentials,
                  ),
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: theme.dividerColor,
                  ),
                  _AccountRow(
                    label: l10n.authEmailLabel,
                    value: email,
                    onTap: auth.canEditCredentials
                        ? () => context.push('/profile/change-email')
                        : null,
                    showChevron: auth.canEditCredentials,
                  ),
                  if (auth.canEditCredentials) ...[
                    Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: theme.dividerColor,
                    ),
                    _AccountRow(
                      label: l10n.authPasswordLabel,
                      value: '••••••••',
                      onTap: () => context.push('/profile/change-password'),
                    ),
                  ],
                ],
              ),
            ),
            if (!auth.canEditCredentials) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  l10n.profileSocialAccountCredentials,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                    height: 1.4,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 32),
            _AccountDangerSection(
              displayName: displayName,
              onLogout: () => _handleLogout(context, ref),
              onDeleteAccount: () => _handleDeleteAccount(context, ref),
              onAccountDeletionInfo: () =>
                  context.push('/legal/account-deletion'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showLogoutBottomSheet(context);
    if (confirmed != true || !context.mounted) return;

    await ref.read(authProvider.notifier).signOut();
    if (context.mounted) {
      context.go('/welcome');
    }
  }

  static Future<void> _handleDeleteAccount(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final auth = ref.read(authProvider);
    final result = await showDeleteAccountBottomSheet(
      context,
      requirePassword: auth.canEditCredentials,
    );
    if (result == null || !context.mounted) return;

    try {
      await ref
          .read(authProvider.notifier)
          .deleteAccount(
            currentPassword: result.password,
            clearUserData: () =>
                ref.read(favoritesRepositoryProvider).clearAll(),
          );
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).profileDeleteAccountError,
            ),
          ),
        );
      }
      return;
    }

    if (context.mounted) context.go('/welcome');
  }
}

class const _AccountRow({
  required final String label,
  required final String value,
  final VoidCallback? onTap,
  final bool showChevron = true,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),
          if (showChevron) ...[
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
            ),
          ],
        ],
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}

class const _AccountDangerSection({
  required final String displayName,
  required final VoidCallback onLogout,
  required final VoidCallback onDeleteAccount,
  required final VoidCallback onAccountDeletionInfo,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    const logoutRed = Color(0xFFE3350D);

    return Column(
      children: [
        Text(
          l10n.profileLoggedInAs(displayName),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        AuthHubNarrowFrame(
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: onLogout,
              style: OutlinedButton.styleFrom(
                foregroundColor: logoutRed,
                side: const BorderSide(color: logoutRed, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                l10n.profileLogoutButton,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: onDeleteAccount,
          style: TextButton.styleFrom(foregroundColor: logoutRed),
          child: Text(l10n.profileDeleteAccountButton),
        ),
        TextButton(
          onPressed: onAccountDeletionInfo,
          child: Text(l10n.profileAccountDeletionLink),
        ),
      ],
    );
  }
}
