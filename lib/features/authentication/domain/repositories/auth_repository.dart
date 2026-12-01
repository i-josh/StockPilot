import '../entities/business.dart';
import '../entities/user_profile.dart';

enum SignUpOutcome { signedIn, confirmationRequired }

abstract interface class AuthRepository {
  Stream<String?> userIdChanges();

  String? get currentUserId;

  Future<void> signIn({required String email, required String password});

  Future<SignUpOutcome> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> signOut();

  /// Sends a one-time recovery code to [email].
  Future<void> requestPasswordReset(String email);

  /// Verifies the recovery code and sets [newPassword].
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });
}

abstract interface class BusinessRepository {
  Future<Business?> getCurrentBusiness(String userId);

  Future<Business> createBusiness({
    required String name,
    String currencyCode,
    String? phone,
    String? email,
    String? address,
  });

  Future<Business> updateBusiness(Business business);
}

abstract interface class ProfileRepository {
  Future<UserProfile?> getProfile(String userId);

  Future<UserProfile> updateProfile(UserProfile profile);
}
