import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../../../core/widgets/feedback/primary_toast.dart';
import '../../data/contact_repository.dart';

/// Phone verification and revocable discovery consent, shared by settings/invites.
class ContactPhonePanel extends ConsumerStatefulWidget {
  const ContactPhonePanel({this.verifiedChild, super.key});
  final Widget? verifiedChild;
  @override
  ConsumerState<ContactPhonePanel> createState() => _ContactPhonePanelState();
}

class _ContactPhonePanelState extends ConsumerState<ContactPhonePanel> {
  final phone = TextEditingController();
  final code = TextEditingController();
  bool codeSent = false;
  bool discoverable = false;
  bool busy = false;
  @override
  void dispose() {
    phone.dispose();
    code.dispose();
    super.dispose();
  }

  Future<void> perform(Future<void> Function(ContactRepository) action) async {
    if (busy) return;
    setState(() {
      busy = true;
    });
    try {
      await action(ref.read(contactRepositoryProvider));
    } catch (e) {
      if (mounted) showPrimaryToast(context, contactError(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(contactPhoneProvider, (previous, next) {
      if (next.hasError && previous?.error != next.error) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) showPrimaryToast(context, contactError(next.error!));
        });
      }
    });
    return ref
        .watch(contactPhoneProvider)
        .when(
          loading: () =>
              const AppLoadingIndicator(label: 'Loading contact settings'),
          error: (_, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Contact settings are unavailable right now.'),
              TextButton.icon(
                onPressed: () => ref.invalidate(contactPhoneProvider),
                icon: const AppIcon(
                  AppIcons.refreshRounded,
                  size: AppSizes.inputIcon,
                ),
                label: const Text('Try again'),
              ),
            ],
          ),
          data: (status) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (status.verified) ...[
                Text(
                  'Verified number: ${status.phone}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Let my contacts find me'),
                  subtitle: const Text(
                    'Only people who already have your number can match your account.',
                  ),
                  value: status.discoverable,
                  onChanged: busy
                      ? null
                      : (value) => perform((repo) async {
                          await repo.setDiscoverable(value);
                          ref.invalidate(contactPhoneProvider);
                        }),
                ),
                TextButton.icon(
                  onPressed: busy
                      ? null
                      : () => perform((repo) async {
                          await repo.removePhone();
                          if (!mounted) return;
                          setState(() {
                            codeSent = false;
                            code.clear();
                            phone.clear();
                            discoverable = false;
                          });
                          ref.invalidate(contactPhoneProvider);
                        }),
                  icon: const AppIcon(AppIcons.closeRounded, size: 16),
                  label: const Text('Remove my number'),
                ),
                const SizedBox(height: AppSpacing.md),
                if (widget.verifiedChild != null) widget.verifiedChild!,
              ] else ...[
                const Text(
                  'Verify your own phone number before finding friends. Your number stays private and is never shown on your public profile.',
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: phone,
                  label: 'Your phone number',
                  hint: '+250 7…',
                  keyboardType: TextInputType.phone,
                  icon: AppIcons.callOutlined,
                  enabled: !busy,
                ),
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: codeSent
                      ? 'Send a new code'
                      : 'Send verification code',
                  icon: AppIcons.sendOutlined,
                  loading: busy,
                  onPressed: () => perform((repo) async {
                    await repo.requestCode(phone.text.trim());
                    if (mounted) {
                      setState(() {
                        codeSent = true;
                        code.clear();
                      });
                    }
                  }),
                ),
                if (codeSent) ...[
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: code,
                    label: 'SMS verification code',
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    icon: AppIcons.lockOutline,
                    enabled: !busy,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Let my contacts find me'),
                    value: discoverable,
                    onChanged: busy
                        ? null
                        : (v) => setState(() => discoverable = v),
                  ),
                  PrimaryButton(
                    label: 'Verify number',
                    icon: AppIcons.checkRounded,
                    loading: busy,
                    onPressed: () => perform((repo) async {
                      await repo.confirmCode(code.text.trim(), discoverable);
                      ref.invalidate(contactPhoneProvider);
                    }),
                  ),
                ],
              ],
            ],
          ),
        );
  }
}
