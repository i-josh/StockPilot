import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stockpilot/app/theme/app_theme.dart';
import 'package:stockpilot/core/widgets/state_views.dart';
import 'package:stockpilot/core/widgets/status_badge.dart';
import 'package:stockpilot/features/authentication/presentation/providers/session_providers.dart';
import 'package:stockpilot/features/products/presentation/widgets/product_widgets.dart';

import '../helpers/fixtures.dart';

Widget _wrap(Widget child) => ProviderScope(
  overrides: [
    currencyCodeProvider.overrideWithValue('NGN'),
    syncStatusProvider.overrideWith((ref, id) => Stream.value(SyncStatus.none)),
  ],
  child: MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  testWidgets('StockBadge reflects stock levels', (tester) async {
    await tester.pumpWidget(
      _wrap(StockBadge(product: buildProduct(stockQuantity: 0))),
    );
    expect(find.text('Out of stock'), findsOneWidget);

    await tester.pumpWidget(
      _wrap(StockBadge(product: buildProduct(stockQuantity: 42))),
    );
    expect(find.text('42 pcs'), findsOneWidget);
  });

  testWidgets('ProductCard shows name, category and formatted price', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(ProductCard(product: buildProduct())));

    expect(find.text('Peak Evaporated Milk 160g'), findsOneWidget);
    expect(find.text('Dairy & Breakfast'), findsOneWidget);
    expect(find.textContaining('650'), findsOneWidget);
  });

  testWidgets('StatusBadge truncates long labels instead of overflowing', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const SizedBox(
          width: 90,
          child: Row(
            children: [
              Flexible(
                child: StatusBadge(
                  label: 'Phones & Accessories',
                  icon: Icons.check_circle_rounded,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('ErrorView offers a retry action', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      _wrap(
        ErrorView(
          error: 'Could not load products',
          onRetry: () => retried = true,
        ),
      ),
    );

    expect(find.text('Could not load products'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retried, isTrue);
  });
}
