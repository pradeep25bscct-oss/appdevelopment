import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/core/pregnancy_calculator.dart';
import 'package:rainwater_calculator/providers/vault_controller.dart';
import 'package:rainwater_calculator/services/auth_service.dart';

void main() {
  test('PregnancyCalculator computes EDD and trimesters accurately', () {
    final lmp = DateTime(2026, 1, 1);
    final edd = PregnancyCalculator.estimatedDueDate(lmp);
    expect(edd, DateTime(2026, 10, 8));
    expect(PregnancyCalculator.trimesterForWeek(8), 1);
    expect(PregnancyCalculator.trimesterForWeek(20), 2);
    expect(PregnancyCalculator.trimesterForWeek(34), 3);
    expect(
      PregnancyCalculator.statusForDueWeek(
        isCompleted: false,
        dueWeek: 12,
        currentWeek: 18,
      ),
      ScheduleStatus.overdue,
    );
  });

  testWidgets('AntenatalVault starts on glass Sign In / Sign Up screen', (tester) async {
    final controller = VaultController();
    await tester.pumpWidget(
      AntenatalVaultApp(
        controller: controller,
        skipInitialAuthRestore: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('AntenatalVault'), findsOneWidget);
    expect(find.text('Sign In'), findsWidgets);
    expect(find.text('Sign Up'), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);
  });

  testWidgets('New signed-in user sees Onboarding form for family & doctor details',
      (tester) async {
    final controller = VaultController();
    await tester.pumpWidget(
      AntenatalVaultApp(
        controller: controller,
        skipInitialAuthRestore: true,
        initialUser: const AuthUser(
          id: 'test_u1',
          email: 'ananya@example.com',
          fullName: 'Ananya Sharma',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Personalize Your Vault'), findsOneWidget);
    expect(find.text('Mother Details'), findsOneWidget);
    expect(find.text('Husband / Partner & Emergency'), findsOneWidget);
    expect(find.text('Doctor & Clinic'), findsOneWidget);
  });

  testWidgets('Authenticated shell renders all five glass nav tabs', (tester) async {
    final controller = VaultController();
    await tester.pumpWidget(
      AntenatalVaultApp(
        controller: controller,
        skipInitialAuthRestore: true,
        skipOnboarding: true,
        initialUser: const AuthUser(
          id: 'test_u1',
          email: 'ananya@example.com',
          fullName: 'Ananya Sharma',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('AntenatalVault'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Visits'), findsOneWidget);
    expect(find.text('Tests'), findsOneWidget);
    expect(find.text('Alerts'), findsOneWidget);
    expect(find.text('Vault'), findsOneWidget);
  });

  test('Appointment summary export includes key health metrics', () {
    final controller = VaultController();
    final summary = controller.buildAppointmentSummaryText();
    expect(summary, contains('ANTENATALVAULT'));
    expect(summary, contains('DAILY SUPPLEMENTS'));
    expect(controller.supplements.isNotEmpty, true);
    expect(controller.bagItems.isNotEmpty, true);
  });
}
