import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/app_env.dart';
import '../application/account_data_service.dart';
import '../../../shared/app_brand.dart';
import '../../../shared/app_language.dart';
import '../../../shared/app_state.dart';
import '../../../shared/ui/theme/app_theme.dart';
import '../../../shared/ui/widgets/premium_card.dart';
import '../../../shared/ui/widgets/premium_screen.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../application/auth_controller.dart';
import 'widgets/continue_as_guest_button.dart';
import 'widgets/otp_code_input.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({
    super.key,
    this.initialEmail = '',
    this.startInCodeMode = false,
    this.linkGuest = false,
  });

  final String initialEmail;
  final bool startInCodeMode;
  final bool linkGuest;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _codeSent = false;
  String? _submittedEmail;
  String? _verificationError;
  Timer? _resendTimer;
  int _secondsUntilResend = 60;
  bool _deleting = false;
  String get _emailFormPath => widget.linkGuest ? '/auth?link=1' : '/auth';

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.initialEmail;
    _submittedEmail =
        widget.initialEmail.trim().isEmpty ? null : widget.initialEmail.trim();
    _codeSent = widget.startInCodeMode;
    if (_codeSent) {
      _startResendCountdown();
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _resendTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final controller = ref.read(authControllerProvider);
    final isConfigured = AppEnv.hasSupabaseConfig;
    final isBusy = appState.isLoading || _deleting;
    final showAccount =
        appState.isAuthenticated && !(appState.isAnonymous && widget.linkGuest);
    final strings = stringsFor(ref);

    if (_codeSent) {
      return _buildCodeCheckScreen(
        context: context,
        controller: controller,
        strings: strings,
        isConfigured: isConfigured,
        isBusy: isBusy,
      );
    }

    return Scaffold(
      appBar: AppTopBar(
        title: appName,
        strings: strings,
        backPath: widget.linkGuest ? '/auth' : '/splash',
      ),
      body: PremiumScreen(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          24 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                appName,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 12),
              Text(
                strings.welcomeTagline,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 24),
              if (showAccount) ...[
                PremiumCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppTheme.primary.withValues(alpha: 0.16),
                            ),
                            child: const Icon(Icons.person_outline),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  appState.displayName ??
                                      strings.defaultUserName,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(appState.isAnonymous
                                    ? strings.guestSessionDescription
                                    : strings.signedInDescription(
                                        appState.authEmail)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => context.go('/dashboard'),
                          child: Text(strings.openProfileOrDashboardButton),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: isBusy
                        ? null
                        : appState.isAnonymous
                            ? () => context.push('/auth?link=1')
                            : () async {
                                try {
                                  await controller.signOut();
                                } catch (error) {
                                  _showMessage(
                                      strings.verifyCodeErrorMessage(error));
                                }
                              },
                    child: Text(appState.isAnonymous
                        ? strings.linkGuestEmail
                        : strings.signOutButton),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: isBusy ? null : () => _exportMyData(strings),
                    child: Text(strings.exportMyDataButton),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: isBusy
                        ? null
                        : () => _confirmDeleteMyData(strings, controller),
                    child: Text(strings.deleteMyDataButton),
                  ),
                ),
              ] else ...[
                PremiumCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.linkGuest
                            ? strings.linkGuestEmail
                            : strings.welcomeScreenTitle,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.linkGuest
                            ? strings.linkGuestDescription
                            : isConfigured
                                ? strings.loginDescription
                                : strings.loginMissingConfig,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        enabled: isConfigured && !_codeSent && !isBusy,
                        decoration: InputDecoration(
                          labelText: strings.emailLabel,
                          hintText: strings.emailHint,
                        ),
                      ),
                      if (_codeSent) ...[
                        const SizedBox(height: 16),
                        TextField(
                          controller: _codeController,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          enabled: !isBusy,
                          decoration: InputDecoration(
                            labelText: strings.accessCodeLabel,
                            hintText: strings.accessCodeHint,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: !isConfigured || isBusy
                        ? null
                        : () async {
                            if (_codeSent) {
                              await _verifyCode(controller);
                              return;
                            }

                            await _sendCode(controller);
                          },
                    child: Text(_codeSent
                        ? strings.verifyCodeButton
                        : strings.receiveAccessCodeButton),
                  ),
                ),
                if (!widget.linkGuest) ...[
                  const SizedBox(height: 12),
                  const ContinueAsGuestButton(),
                ],
                if (_codeSent) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: isBusy ? null : () => context.go('/auth'),
                      child: Text(strings.changeEmailButton),
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 16),
              Wrap(
                children: [
                  TextButton(
                    onPressed: () => _openHelpPage('privacy.html'),
                    child: Text(strings.isEnglish ? 'Privacy' : 'Privacidad'),
                  ),
                  TextButton(
                    onPressed: () => _openHelpPage('support.html'),
                    child: Text(strings.isEnglish ? 'Support' : 'Soporte'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCodeCheckScreen({
    required BuildContext context,
    required AuthController controller,
    required AppStrings strings,
    required bool isConfigured,
    required bool isBusy,
  }) {
    final email = _submittedEmail ?? _emailController.text.trim();
    final code = _codeController.text;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              18,
              24,
              24 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    onPressed: isBusy ? null : () => context.go(_emailFormPath),
                    tooltip: strings.changeEmailButton,
                    style: IconButton.styleFrom(
                      foregroundColor: AppTheme.charcoal,
                      backgroundColor: AppTheme.surface,
                      side: const BorderSide(color: AppTheme.border),
                    ),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
                const Spacer(flex: 2),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    strings.otpCheckLabel,
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  strings.otpCheckTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppTheme.charcoal,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  strings.otpCheckDescription(email),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.charcoal,
                        height: 1.45,
                      ),
                ),
                const SizedBox(height: 32),
                OtpCodeInput(
                  controller: _codeController,
                  enabled: !isBusy,
                  onChanged: (value) {
                    setState(() => _verificationError = null);
                    if (value.length == 6 && isConfigured && !isBusy) {
                      FocusScope.of(context).unfocus();
                      unawaited(_verifyCode(controller));
                    }
                  },
                  label: strings.accessCodeLabel,
                ),
                if (_verificationError != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _verificationError!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                  ),
                ],
                const SizedBox(height: 24),
                TextButton(
                  onPressed: isBusy || _secondsUntilResend > 0
                      ? null
                      : () => _resendCode(controller),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primary,
                    disabledForegroundColor:
                        AppTheme.charcoal.withValues(alpha: 0.45),
                  ),
                  child: Text(
                    _secondsUntilResend > 0
                        ? strings.resendCodeIn(_secondsUntilResend)
                        : strings.resendCodeButton,
                  ),
                ),
                const Spacer(flex: 3),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: !isConfigured || isBusy || code.length != 6
                        ? null
                        : () {
                            FocusScope.of(context).unfocus();
                            unawaited(_verifyCode(controller));
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: AppTheme.onPrimary,
                      disabledBackgroundColor:
                          AppTheme.primary.withValues(alpha: 0.32),
                      disabledForegroundColor: AppTheme.charcoal,
                    ),
                    child: isBusy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppTheme.onPrimary,
                            ),
                          )
                        : Text(strings.verifyCodeButton),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: isBusy ? null : () => context.go(_emailFormPath),
                  style:
                      TextButton.styleFrom(foregroundColor: AppTheme.charcoal),
                  child: Text(strings.changeEmailButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _startResendCountdown() {
    _resendTimer?.cancel();
    _secondsUntilResend = 60;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _secondsUntilResend <= 1) {
        timer.cancel();
        if (mounted) {
          setState(() => _secondsUntilResend = 0);
        }
        return;
      }
      setState(() => _secondsUntilResend--);
    });
  }

  Future<void> _resendCode(AuthController controller) async {
    final strings = stringsFor(ref);
    final email = _submittedEmail ?? _emailController.text.trim();

    try {
      await controller.sendSignInCode(email, linkGuest: widget.linkGuest);
      if (!mounted) {
        return;
      }
      _startResendCountdown();
      _showMessage(strings.codeSentMessage);
    } catch (error) {
      _showMessage(strings.sendCodeErrorMessage(error));
    }
  }

  Future<void> _sendCode(AuthController controller) async {
    final strings = stringsFor(ref);
    final email = _emailController.text.trim();

    if (!_looksLikeEmail(email)) {
      _showMessage(strings.invalidEmailMessage);
      return;
    }

    try {
      await controller.sendSignInCode(email, linkGuest: widget.linkGuest);

      if (!mounted) {
        return;
      }

      _submittedEmail = email;
      _showMessage(strings.codeSentMessage);
      if (!mounted) {
        return;
      }

      context.go(Uri(path: '/auth/verify', queryParameters: {
        'email': email,
        if (widget.linkGuest) 'link': '1',
      }).toString());
    } catch (error) {
      _showMessage(strings.sendCodeErrorMessage(error));
    }
  }

  Future<void> _verifyCode(AuthController controller) async {
    final strings = stringsFor(ref);
    final email = _submittedEmail ?? _emailController.text.trim();
    final token = _codeController.text.replaceAll(RegExp(r'\D'), '');

    if (!_looksLikeEmail(email)) {
      _showMessage(strings.staleEmailMessage);
      return;
    }

    if (token.length != 6) {
      _showMessage(strings.invalidAccessCodeMessage);
      return;
    }

    try {
      await controller.verifySignInCode(
        email: email,
        token: token,
        linkGuest: widget.linkGuest,
      );
      if (!mounted) {
        return;
      }

      // Auth state refreshes asynchronously; onboarding is valid for new and
      // returning users, and the router redirects completed profiles home.
      context.go(widget.linkGuest ? '/dashboard' : '/onboarding');
    } catch (error) {
      if (mounted) {
        setState(
          () => _verificationError = strings.verifyCodeErrorMessage(error),
        );
      }
    }
  }

  Future<void> _exportMyData(AppStrings strings) async {
    try {
      final payload = await ref.read(accountDataServiceProvider).exportMyData();
      final text = const JsonEncoder.withIndent('  ').convert(payload);
      if (!mounted) {
        return;
      }

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(strings.exportMyDataButton),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: SelectableText('${strings.exportReadyMessage}\n\n$text'),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(strings.cancelButton),
            ),
            FilledButton(
              onPressed: () async {
                final navigator = Navigator.of(dialogContext);
                await Clipboard.setData(ClipboardData(text: text));
                if (!mounted || !navigator.mounted) {
                  return;
                }
                navigator.pop();
                _showMessage(strings.dataCopiedMessage);
              },
              child: Text(strings.copyExportButton),
            ),
          ],
        ),
      );
    } catch (error) {
      _showMessage(error.toString());
    }
  }

  Future<void> _confirmDeleteMyData(
    AppStrings strings,
    AuthController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.deleteMyDataButton),
        content: Text(strings.deleteMyDataWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.deleteMyDataConfirm),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted || _deleting) {
      return;
    }

    final account = ref.read(appStateProvider);
    final userId = account.userId;
    if (userId == null) return;
    setState(() => _deleting = true);
    try {
      await ref.read(accountDataServiceProvider).deleteAccount();
      await controller.signOut();
      await controller.clearLocalSyncedData(userId);
      if (!mounted) {
        return;
      }
      _showMessage(strings.dataDeletedMessage);
      context.go('/splash');
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  bool _looksLikeEmail(String value) {
    return value.contains('@') && value.contains('.');
  }

  Future<void> _openHelpPage(String page) async {
    final url = Uri.https('x11pro.github.io', '/Myfit/$page');
    try {
      if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // The URL remains available when there is no browser to launch.
    }
    _showMessage(url.toString());
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
