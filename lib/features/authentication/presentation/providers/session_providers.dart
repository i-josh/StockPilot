import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/providers.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../data/repositories/supabase_auth_repository.dart';
import '../../domain/entities/business.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SupabaseAuthRepository(ref.watch(supabaseClientProvider)),
);

final businessRepositoryProvider = Provider<BusinessRepository>(
  (ref) => SupabaseBusinessRepository(ref.watch(supabaseClientProvider)),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => SupabaseProfileRepository(ref.watch(supabaseClientProvider)),
);

final _userIdStreamProvider = StreamProvider<String?>(
  (ref) => ref.watch(authRepositoryProvider).userIdChanges(),
);

/// The signed-in user's id, or null. Only notifies when the user changes,
/// not on token refreshes.
final currentUserIdProvider = Provider<String?>((ref) {
  ref.watch(_userIdStreamProvider);
  return ref.watch(authRepositoryProvider).currentUserId;
});

class CurrentBusinessNotifier extends AsyncNotifier<Business?> {
  @override
  Future<Business?> build() async {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return null;
    return ref.watch(businessRepositoryProvider).getCurrentBusiness(userId);
  }

  Future<void> create({
    required String name,
    String? phone,
    String? email,
    String? address,
  }) async {
    final business = await ref
        .read(businessRepositoryProvider)
        .createBusiness(
          name: name,
          currencyCode: CurrencyFormatter.defaultCurrencyCode,
          phone: phone,
          email: email,
          address: address,
        );
    state = AsyncData(business);
  }

  Future<void> save(Business business) async {
    final updated = await ref
        .read(businessRepositoryProvider)
        .updateBusiness(business);
    state = AsyncData(updated);
  }

  Future<void> reload() async {
    state = const AsyncLoading<Business?>();
    ref.invalidateSelf();
    await future;
  }
}

final currentBusinessProvider =
    AsyncNotifierProvider<CurrentBusinessNotifier, Business?>(
      CurrentBusinessNotifier.new,
    );

/// The active business id. Only read below the authenticated shell, where the
/// router guarantees a business exists.
final businessIdProvider = Provider<String>((ref) {
  final business = ref.watch(currentBusinessProvider).value;
  if (business == null) {
    throw const AppException('No active business. Please sign in again.');
  }
  return business.id;
});

final currencyCodeProvider = Provider<String>(
  (ref) =>
      ref.watch(currentBusinessProvider).value?.currencyCode ??
      CurrencyFormatter.defaultCurrencyCode,
);

class CurrentProfileNotifier extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() async {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return null;
    return ref.watch(profileRepositoryProvider).getProfile(userId);
  }

  Future<void> save(UserProfile profile) async {
    final updated = await ref
        .read(profileRepositoryProvider)
        .updateProfile(profile);
    state = AsyncData(updated);
  }
}

final currentProfileProvider =
    AsyncNotifierProvider<CurrentProfileNotifier, UserProfile?>(
      CurrentProfileNotifier.new,
    );

/// True while the user verifies a recovery code and sets a new password.
/// Verifying the code signs the user in, so the router must not navigate away
/// until the password update has finished.
class PasswordRecoveryNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final passwordRecoveryInProgressProvider =
    NotifierProvider<PasswordRecoveryNotifier, bool>(
      PasswordRecoveryNotifier.new,
    );

class AuthController {
  AuthController(this._ref);

  final Ref _ref;

  AuthRepository get _repository => _ref.read(authRepositoryProvider);

  Future<void> signIn(String email, String password) =>
      _repository.signIn(email: email, password: password);

  Future<SignUpOutcome> signUp(
    String fullName,
    String email,
    String password,
  ) => _repository.signUp(fullName: fullName, email: email, password: password);

  Future<void> requestPasswordReset(String email) =>
      _repository.requestPasswordReset(email);

  Future<void> resetPassword(
    String email,
    String code,
    String newPassword,
  ) async {
    final recovery = _ref.read(passwordRecoveryInProgressProvider.notifier);
    recovery.set(true);
    try {
      await _repository.resetPassword(
        email: email,
        code: code,
        newPassword: newPassword,
      );
    } finally {
      recovery.set(false);
    }
  }

  /// Signs out and removes cached business data from the device.
  Future<void> signOut() async {
    await _ref.read(appDatabaseProvider).clearAll();
    await _repository.signOut();
  }
}

final authControllerProvider = Provider<AuthController>(AuthController.new);
