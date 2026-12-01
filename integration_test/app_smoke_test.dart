import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stockpilot/app/app.dart';

/// Smoke test that runs on a device or simulator. Full end-to-end flows
/// against a Supabase test project are tracked in docs/BACKLOG.md.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows setup instructions when Supabase is not configured', (
    tester,
  ) async {
    await tester.pumpWidget(const ConfigurationErrorApp());
    expect(find.textContaining('Supabase is not configured'), findsOneWidget);
  });
}
