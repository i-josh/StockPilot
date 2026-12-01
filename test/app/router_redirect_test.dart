import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockpilot/app/router/app_router.dart';
import 'package:stockpilot/app/router/routes.dart';

void main() {
  String? redirect(
    String location, {
    bool signedIn = true,
    AsyncValue<Object?> business = const AsyncData<Object?>('business'),
    bool recovering = false,
  }) => resolveRedirect(
    location: location,
    isSignedIn: signedIn,
    business: business,
    recoveringPassword: recovering,
  );

  test('signed-out users can only reach auth routes', () {
    expect(redirect(Routes.dashboard, signedIn: false), Routes.login);
    expect(redirect(Routes.register, signedIn: false), isNull);
    expect(redirect(Routes.forgotPassword, signedIn: false), isNull);
  });

  test('users without a business are sent to onboarding', () {
    const none = AsyncData<Object?>(null);
    expect(redirect(Routes.dashboard, business: none), Routes.onboarding);
    expect(redirect(Routes.onboarding, business: none), isNull);
  });

  test('waits on the splash screen while the business loads or fails', () {
    expect(
      redirect(Routes.products, business: const AsyncLoading()),
      Routes.splash,
    );
    expect(
      redirect(
        Routes.products,
        business: const AsyncError<Object?>('x', StackTrace.empty),
      ),
      Routes.splash,
    );
  });

  test('signed-in users with a business leave auth screens', () {
    expect(redirect(Routes.login), Routes.dashboard);
    expect(redirect(Routes.onboarding), Routes.dashboard);
    expect(redirect(Routes.products), isNull);
  });

  test('stays on the reset screen while a password recovery completes', () {
    expect(redirect(Routes.forgotPassword, recovering: true), isNull);
  });
}
