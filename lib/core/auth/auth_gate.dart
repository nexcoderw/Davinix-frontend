import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../widgets/feedback/primary_toast.dart';
import '../../features/authentication/presentation/providers/auth_providers.dart';

Future<bool> requireAuthentication(
  BuildContext context,
  WidgetRef ref, {
  required String action,
}) async {
  if (ref.read(authControllerProvider).user != null) return true;

  showPrimaryToast(
    context,
    'Sign in to $action.',
    variant: AppToastVariant.information,
    icon: AppIcons.lockPersonOutlined,
    actionLabel: 'Sign in',
    actionIcon: AppIcons.loginRounded,
    onAction: () {
      if (context.mounted) context.push('/login');
    },
  );
  return false;
}
