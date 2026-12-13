import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../../core/widgets/icons/app_icon.dart';

const _topics = [
  (
    'Account and login',
    'Use Sign in from the top bar. If you forgot your password, choose Forgot password on the login page. Your profile settings let you update your name and photo.',
  ),
  (
    'Reading chapters',
    'Open a story from Home or Stories. Swipe sideways or use the chapter selector to change chapters. Likes, comments, sharing and chapter invitations are available in the reader.',
  ),
  (
    'Contact discovery',
    'Open Profile → Contact discovery. Verify your own phone number with an SMS code, then choose whether contacts can find you. Contact access is requested only when you choose Find my phone contacts. Manual phone lookup is available if access is denied. If SMS verification is unavailable, try again later.',
  ),
  (
    'Notifications',
    'Open Notifications from your profile. Tap a notification to open its linked page, or mark it as read. Notification preferences are available from the settings icon.',
  ),
  (
    'Voice and video calls',
    'Readers must follow each other before messaging or calling. Open the chapter reader list to find someone reading with you. Allow microphone or camera access when starting a call.',
  ),
  (
    'Privacy and permissions',
    'Your phone number is private. Turn off contact discovery or remove your number in contact settings. You can change contact, microphone and camera permissions in your device settings.',
  ),
  (
    'Subscriptions and payments',
    'Open Subscription in your profile to view membership options. Payment history lists transactions recorded for your account. Plan details are shown before checkout.',
  ),
];

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});
  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = search.text.trim().toLowerCase();
    final topics = _topics
        .where(
          (topic) => '${topic.$1} ${topic.$2}'.toLowerCase().contains(query),
        )
        .toList();
    return Scaffold(
      appBar: const AppTopBar(title: 'Help & Support'),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xxl,
            ),
            children: [
              Text(
                'How can we help?',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'Find answers about account access, reading, community, and membership.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: context.appColors.secondaryText,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppSearchField(
                controller: search,
                label: 'Search help',
                hint: 'Search supported topics',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.md),
              if (topics.isEmpty)
                const AppEmptyState(
                  title: 'No matching help topics',
                  message:
                      'Try a different account, reading, or community term.',
                ),
              for (final topic in topics)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Material(
                    key: ValueKey('help-topic-${topic.$1}'),
                    color: Theme.of(context).colorScheme.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.input),
                      side: BorderSide(color: context.appColors.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ExpansionTile(
                      trailing: const RotatedBox(
                        quarterTurns: 1,
                        child: AppIcon(
                          AppIcons.chevronRight,
                          size: AppSizes.inputIcon,
                        ),
                      ),
                      key: ValueKey(topic.$1),
                      leading: const AppIcon(
                        AppIcons.helpOutline,
                        size: AppSizes.inputIcon,
                      ),
                      title: Text(
                        topic.$1,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        AppSpacing.md,
                      ),
                      children: [
                        Text(
                          topic.$2,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              TextButton.icon(
                onPressed: () => context.push('/settings/contacts'),
                icon: const AppIcon(
                  AppIcons.peopleOutline,
                  size: AppSizes.inputIcon,
                ),
                label: const Text('Open contact settings'),
              ),
              TextButton.icon(
                onPressed: () => context.push('/notifications'),
                icon: const AppIcon(
                  AppIcons.notificationsNone,
                  size: AppSizes.inputIcon,
                ),
                label: const Text('Open notifications'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
