import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_shell.dart';
import 'driver_shell.dart';
import 'features/auth/auth_store.dart';
import 'features/auth/login_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/onboarding/onboarding_store.dart';
import 'features/notifications/notifications_store.dart';
import 'services/notifications_service.dart';

class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthStore>();
    final inbox = context.watch<NotificationsInboxStore>();
    final onboarding = context.watch<OnboardingStore>();
    context.read<NotificationsService>().attachInbox(inbox);

    if (!onboarding.seen) {
      return const OnboardingPage();
    }

    if (!auth.loggedIn) {
      return const LoginPage();
    }

    if (auth.role == 'driver') {
      return const DriverShell();
    }

    return const AppShell();
  }
}
