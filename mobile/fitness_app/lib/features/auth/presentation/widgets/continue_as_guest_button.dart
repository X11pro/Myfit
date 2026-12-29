import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/app_language.dart';
import '../../../../shared/app_state.dart';
import '../../application/auth_controller.dart';

class ContinueAsGuestButton extends ConsumerStatefulWidget {
  const ContinueAsGuestButton({super.key});

  @override
  ConsumerState<ContinueAsGuestButton> createState() =>
      _ContinueAsGuestButtonState();
}

class _ContinueAsGuestButtonState extends ConsumerState<ContinueAsGuestButton> {
  bool _showOfflineOption = false;

  void _openApp() {
    context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final strings = stringsFor(ref);
    final account = ref.watch(appStateProvider);
    final busy = account.isLoading;
    final hasLocalProfile =
        !account.isAuthenticated && account.isOnboardingComplete;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: busy
              ? null
              : () async {
                  try {
                    await ref.read(authControllerProvider).continueAsGuest();
                    if (mounted) _openApp();
                  } catch (_) {
                    if (mounted) setState(() => _showOfflineOption = true);
                  }
                },
          child: Text(strings.continueGuest),
        ),
        if (_showOfflineOption) Text(strings.guestUnavailable),
        if (_showOfflineOption || hasLocalProfile)
          TextButton(
            onPressed: busy ? null : _openApp,
            child: Text(strings.continueOffline),
          ),
      ],
    );
  }
}
