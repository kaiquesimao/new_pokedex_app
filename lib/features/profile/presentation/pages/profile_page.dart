import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/analytics/app_analytics.dart';
import 'package:pokedex_app/core/providers/package_info_provider.dart';
import 'package:pokedex_app/core/support/app_support_links.dart';
import 'package:pokedex_app/core/support/play_store_platform.dart';
import 'package:pokedex_app/core/theme/app_colors.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/auth/presentation/widgets/auth_hub_action_frame.dart';
import 'package:pokedex_app/features/home_tutorial/domain/home_tutorial_step.dart';
import 'package:pokedex_app/features/home_tutorial/presentation/widgets/home_tutorial_target.dart';
import 'package:pokedex_app/features/notifications/domain/notification_preferences.dart';
import 'package:pokedex_app/features/notifications/domain/notification_schedule_policy.dart';
import 'package:pokedex_app/features/notifications/presentation/notification_providers.dart';
import 'package:pokedex_app/features/offline_pack/presentation/widgets/offline_pack_settings_card.dart';
import 'package:pokedex_app/features/profile/domain/entities/profile_settings.dart';
import 'package:pokedex_app/features/profile/presentation/providers/profile_settings_provider.dart';
import 'package:pokedex_app/features/reviews/presentation/providers/app_review_provider.dart';
import 'package:pokedex_app/features/whats_new/presentation/widgets/whats_new_sheet_launcher.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/app_bottom_nav_bar.dart';
import 'package:pokedex_app/shared/widgets/app_button.dart';
import 'package:pokedex_app/shared/widgets/safe_page_body.dart';

class const ProfilePage({super.key}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await ref.read(authProvider.notifier).refreshAuthenticatedUser();
        if (ref.read(authProvider).isAuthenticated) {
          await ref
              .read(profileSettingsProvider.notifier)
              .ensurePublicRankingProfile();
        }
      } on Object {
        // ponytail: best-effort sync when opening profile
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final settings = ref.watch(profileSettingsProvider);
    final notificationPrefs = ref.watch(notificationPreferencesProvider);
    final notificationsSupported = ref
        .watch(notificationEngineProvider)
        .isSupported;
    final permissionAsync = ref.watch(notificationPermissionGrantedProvider);
    final packageInfo = ref.watch(packageInfoProvider);
    final showPlayStore = ref.watch(canOfferPlayStoreProvider);
    final l10n = AppLocalizations.of(context);

    final versionLabel = packageInfo.when(
      data: (info) => '${info.version} (${info.buildNumber})',
      loading: () => l10n.aboutVersionLoading,
      error: (_, _) => l10n.aboutVersionUnavailable,
    );

    return Scaffold(
      body: SafePageBody(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            AppBottomNavBar.overlayHeight(context),
          ),
          children: [
            if (auth.isAuthenticated) ...[
              _AccountSummaryCard(
                name: auth.displayName ?? l10n.authDefaultTrainerName,
                subtitle: auth.email ?? l10n.profileAccountManageHint,
                onTap: () => context.push('/profile/account'),
              ),
            ] else ...[
              _GuestAccountSection(
                onLogin: () => context.push('/login'),
                onRegister: () => context.push('/register'),
              ),
            ],
            const SizedBox(height: 24),
            _SupportProjectSection(
              showPlayStore: showPlayStore,
              onSupportTap: () => _handleSupportProject(
                context,
                ref.read(appAnalyticsProvider),
              ),
            ),
            const SizedBox(height: 24),
            OfflinePackSettingsCard(
              labels: OfflinePackLabels(
                title: l10n.offlinePackTitle,
                statusReady: l10n.offlinePackStatusReady,
                statusPaused: l10n.offlinePackStatusPaused,
                statusDownloading: l10n.offlinePackStatusDownloading,
                statusError: l10n.offlinePackStatusError,
                includeFullDetailsLabel: l10n.offlinePackIncludeDetailsLabel,
                downloadLabel: l10n.offlinePackDownloadLabel,
                resumeLabel: l10n.offlinePackResumeLabel,
                pauseLabel: l10n.offlinePackPauseLabel,
                retryLabel: l10n.offlinePackRetryLabel,
                clearLabel: l10n.offlinePackClearLabel,
              ),
            ),
            const SizedBox(height: 24),
            _SettingsSections(
              settings: settings,
              notificationPreferences: notificationPrefs,
              notificationsSupported: notificationsSupported,
              notificationPermissionGranted: notificationsSupported
                  ? permissionAsync.value
                  : null,
              versionLabel: versionLabel,
              showPlayStore: showPlayStore,
              onToggleDailyGame: (value) => _toggleNotificationCategory(
                context,
                ref,
                enable: value,
                save: () => ref
                    .read(notificationPreferencesProvider.notifier)
                    .setDailyGameReminders(value: value),
              ),
              onToggleDiscovery: (value) => _toggleNotificationCategory(
                context,
                ref,
                enable: value,
                save: () => ref
                    .read(notificationPreferencesProvider.notifier)
                    .setDiscoveryAndReengagement(value: value),
              ),
              onToggleSupportReview: (value) => _toggleNotificationCategory(
                context,
                ref,
                enable: value,
                save: () => ref
                    .read(notificationPreferencesProvider.notifier)
                    .setSupportAndReview(value: value),
              ),
              onDailyReminderHourChanged: (hour) => _updateDailyReminderHour(
                context,
                ref,
                hour: hour,
              ),
              onOpenNotificationSettings: () => unawaited(
                ref.read(notificationEngineProvider).openSystemSettings(),
              ),
              onToggleAppLanguage: () => _saveSetting(
                context,
                ref,
                () => ref
                    .read(profileSettingsProvider.notifier)
                    .toggleAppLanguage(),
              ),
              onVersionTap: () => unawaited(openChangelogHistory(context, ref)),
              onTermsTap: () => context.push('/legal/terms'),
              onPrivacyTap: () => context.push('/legal/privacy'),
              onRateTap: () => _handleRateApp(context, ref),
              onHelpTap: () => context.push('/profile/help'),
              onAboutTap: () => context.push('/profile/about'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _handleRateApp(
    BuildContext context,
    WidgetRef ref,
  ) async {
    try {
      await ref.read(appReviewControllerProvider).rateFromSettings();
    } on Object {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).profileRateAppError,
          ),
        ),
      );
    }
  }

  static Future<void> _handleSupportProject(
    BuildContext context,
    AppAnalytics analytics,
  ) async {
    analytics.supportDonationClicked(source: 'profile_page');
    try {
      final opened = await AppSupportLinks.openDonationPage();
      if (opened || !context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).profileSupportError),
        ),
      );
    } on Object {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).profileSupportError),
        ),
      );
    }
  }

  static Future<void> _toggleNotificationCategory(
    BuildContext context,
    WidgetRef ref, {
    required bool enable,
    required Future<void> Function() save,
  }) async {
    await save();
    final engine = ref.read(notificationEngineProvider);
    if (engine.isSupported) {
      try {
        final scheduler = ref.read(notificationSchedulerProvider);
        if (enable) {
          final granted = await engine.isPermissionGranted();
          if (!granted) {
            await scheduler.requestPermissionAndReschedule();
          } else {
            await scheduler.reschedule();
          }
        } else {
          await scheduler.reschedule();
        }
      } on Object {
        // Best-effort scheduling update; preference stays persisted.
      }
    }
    if (context.mounted) showProfileSuccessSnackbar(context);
  }

  static Future<void> _updateDailyReminderHour(
    BuildContext context,
    WidgetRef ref, {
    required int hour,
  }) async {
    await ref
        .read(notificationPreferencesProvider.notifier)
        .setDailyReminderHour(hour);
    await ref.read(notificationSchedulerProvider).reschedule();
    if (context.mounted) showProfileSuccessSnackbar(context);
  }

  static Future<void> _saveSetting(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() action,
  ) async {
    await action();
    if (context.mounted) showProfileSuccessSnackbar(context);
  }

  static void showProfileSuccessSnackbar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).profileActionSuccess),
        backgroundColor: AppColorsLight.primary,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class const _AccountSummaryCard({
  required final String name,
  required final String subtitle,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return _SettingsGroup(
      title: l10n.profileAccountTitle,
      children: [
        ListTile(
          leading: CircleAvatar(
            backgroundColor: theme.colorScheme.primaryContainer,
            foregroundColor: theme.colorScheme.onPrimaryContainer,
            child: const Icon(Icons.person_outline),
          ),
          title: Text(
            name,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            subtitle,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          trailing: Icon(
            Icons.chevron_right,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
          ),
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
        ),
      ],
    );
  }
}

class const _GuestAccountSection({
  required final VoidCallback onLogin,
  required final VoidCallback onRegister,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return _SettingsGroup(
      title: l10n.navAccount,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            l10n.authLoginRequiredDescription,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            children: [
              AuthHubActionFrame(
                child: AppButton(
                  label: l10n.authLoginButtonLabel,
                  onPressed: onLogin,
                ),
              ),
              const SizedBox(height: 12),
              AuthHubActionFrame(
                child: AppButton(
                  label: l10n.authWelcomeCreateAccount,
                  variant: AppButtonVariant.outline,
                  onPressed: onRegister,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class const _SupportProjectSection({
  required final bool showPlayStore,
  required final VoidCallback onSupportTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return _SettingsGroup(
      title: l10n.profileSupportLabel,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            showPlayStore ? l10n.aboutSupportBody : l10n.aboutSupportBodyWeb,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              height: 1.4,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: AppButton(
            label: l10n.aboutSupportButton,
            onPressed: onSupportTap,
          ),
        ),
      ],
    );
  }
}

class const _SettingsSections({
  required final ProfileSettings settings,
  required final NotificationPreferences notificationPreferences,
  required final bool notificationsSupported,
  required final bool? notificationPermissionGranted,
  required final String versionLabel,
  required final bool showPlayStore,
  required final ValueChanged<bool> onToggleDailyGame,
  required final ValueChanged<bool> onToggleDiscovery,
  required final ValueChanged<bool> onToggleSupportReview,
  required final ValueChanged<int> onDailyReminderHourChanged,
  required final VoidCallback onOpenNotificationSettings,
  required final VoidCallback onToggleAppLanguage,
  required final VoidCallback onVersionTap,
  required final VoidCallback onTermsTap,
  required final VoidCallback onPrivacyTap,
  required final VoidCallback onRateTap,
  required final VoidCallback onHelpTap,
  required final VoidCallback onAboutTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final startHour = notificationPreferences.quietHoursStartHour
        .toString()
        .padLeft(2, '0');
    final endHour = notificationPreferences.quietHoursEndHour
        .toString()
        .padLeft(2, '0');

    final statusNote = !notificationsSupported
        ? l10n.notificationsWebUnsupportedMessage
        : notificationPermissionGranted == false
        ? l10n.notificationsPermissionDeniedMessage
        : l10n.notificationsQuietHoursSplitNote(
            startHour,
            endHour,
            NotificationSchedulePolicy.defaultOtherWeeklyCap,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SettingsGroup(
          title: l10n.profileNotificationsTitle,
          children: [
            _ToggleRow(
              label: l10n.notificationsDailyGameLabel,
              subtitle: l10n.notificationsDailyGameSubtitle,
              value: notificationPreferences.dailyGameReminders,
              onChanged: onToggleDailyGame,
            ),
            if (notificationsSupported &&
                notificationPreferences.dailyGameReminders)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.notificationsDailyReminderTimeLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.75,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<int>(
                      segments: [
                        for (final hour in dailyReminderHourPresets)
                          ButtonSegment<int>(
                            value: hour,
                            label: Text(
                              '${hour.toString().padLeft(2, '0')}:00',
                            ),
                          ),
                      ],
                      selected: {
                        if (dailyReminderHourPresets.contains(
                          notificationPreferences.dailyReminderHour,
                        ))
                          notificationPreferences.dailyReminderHour
                        else
                          19,
                      },
                      onSelectionChanged: (selection) =>
                          onDailyReminderHourChanged(selection.first),
                    ),
                  ],
                ),
              ),
            _ToggleRow(
              label: l10n.notificationsDiscoveryLabel,
              subtitle: l10n.notificationsDiscoverySubtitle,
              value: notificationPreferences.discoveryAndReengagement,
              onChanged: onToggleDiscovery,
            ),
            _ToggleRow(
              label: l10n.notificationsSupportLabel,
              subtitle: l10n.notificationsSupportSubtitle,
              value: notificationPreferences.supportAndReview,
              onChanged: onToggleSupportReview,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    statusNote,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                      height: 1.35,
                    ),
                  ),
                  if (notificationsSupported &&
                      notificationPermissionGranted == false) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      key: const Key('notifications_open_settings_button'),
                      onPressed: onOpenNotificationSettings,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.settings_outlined, size: 18),
                      label: Text(l10n.notificationsOpenSettingsButton),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        HomeTutorialTarget(
          step: HomeTutorialStepId.settings,
          child: _SettingsGroup(
            title: l10n.profileLanguageTitle,
            children: [
              _ChevronRow(
                label: l10n.profileAppLanguageLabel,
                value: settings.appLanguageLabel,
                onTap: onToggleAppLanguage,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SettingsGroup(
          title: l10n.profileGeneralTitle,
          children: [
            Semantics(
              label: l10n.profileVersionSemantics,
              button: true,
              child: _ChevronRow(
                label: l10n.profileVersionLabel,
                value: versionLabel,
                onTap: onVersionTap,
              ),
            ),
            _ChevronRow(
              label: l10n.profileTermsLabel,
              onTap: onTermsTap,
            ),
            _ChevronRow(
              label: l10n.profilePrivacyLabel,
              onTap: onPrivacyTap,
            ),
            if (showPlayStore)
              _ChevronRow(
                label: l10n.profileRateAppLabel,
                onTap: onRateTap,
              ),
            _ChevronRow(
              label: l10n.profileHelpLabel,
              onTap: onHelpTap,
            ),
            _ChevronRow(
              label: l10n.profileAboutLabel,
              onTap: onAboutTap,
            ),
          ],
        ),
      ],
    );
  }
}

class const _SettingsGroup({
  required final String title,
  required final List<Widget> children,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ),
        Material(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1)
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: theme.dividerColor,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class const _ToggleRow({
  required final String label,
  required final bool value,
  required final ValueChanged<bool> onChanged,
  final String? subtitle,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(label),
      subtitle: subtitle == null ? null : Text(subtitle!),
      value: value,
      onChanged: onChanged,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}

class const _ChevronRow({
  required final String label,
  final String? value,
  final VoidCallback? onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            Text(
              value!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          const SizedBox(width: 4),
          Icon(
            Icons.chevron_right,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
          ),
        ],
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}
