import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fitness_app/app/app.dart';
import 'package:fitness_app/features/dashboard/presentation/dashboard_screen.dart';
import 'package:fitness_app/features/onboarding/presentation/onboarding_screen.dart';
import 'package:fitness_app/shared/app_state.dart';

void main() {
  testWidgets('shows welcome screen in english by default',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyfitApp()));
    await tester.pumpAndSettle();

    expect(find.text('Continue as guest'), findsOneWidget);
    expect(find.text('Killogram'), findsWidgets);
    expect(find.text('Myfit'), findsNothing);
  });

  testWidgets('switches splash copy to spanish when language changes',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyfitApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ESP'));
    await tester.pumpAndSettle();

    expect(find.text('Continuar como invitado'), findsOneWidget);
  });

  testWidgets('guest can reach the dashboard without profile or email',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: MyfitApp()));
    await tester.pumpAndSettle();

    final guest = find.text('Continue as guest');
    await tester.ensureVisible(guest);
    await tester.tap(guest);
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
  });

  testWidgets('a cloud guest can export, delete, or link an email',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(ProviderScope(
      overrides: [appStateProvider.overrideWith(_OnlineGuest.new)],
      child: const MyfitApp(),
    ));
    await tester.pumpAndSettle();
    final open = find.text('Open app');
    await tester.ensureVisible(open);
    await tester.tap(open);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();

    expect(find.text('Link an email'), findsOneWidget);
    expect(find.text('Export my data'), findsOneWidget);
    expect(find.text('Delete account'), findsOneWidget);
    expect(find.text('Sign out'), findsNothing);
  });
}

class _OnlineGuest extends AppStateNotifier {
  @override
  AppState build() => const AppState(
        isLoading: false,
        isAuthenticated: true,
        isOnboardingComplete: false,
        isAnonymous: true,
        userId: 'test-guest',
      );
}
