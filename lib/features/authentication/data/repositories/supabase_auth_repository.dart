import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/business.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  const SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  @override
  Stream<String?> userIdChanges() =>
      _auth.onAuthStateChange.map((state) => state.session?.user.id);

  @override
  String? get currentUserId => _auth.currentUser?.id;

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithPassword(email: email.trim(), password: password);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<SignUpOutcome> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': fullName.trim()},
      );
      return response.session == null
          ? SignUpOutcome.confirmationRequired
          : SignUpOutcome.signedIn;
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    try {
      await _auth.resetPasswordForEmail(email.trim());
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    try {
      await _auth.verifyOTP(
        email: email.trim(),
        token: code.trim(),
        type: OtpType.recovery,
      );
      await _auth.updateUser(UserAttributes(password: newPassword));
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }
}

class SupabaseBusinessRepository implements BusinessRepository {
  const SupabaseBusinessRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Business?> getCurrentBusiness(String userId) async {
    try {
      final row = await _client
          .from('business_members')
          .select('business:businesses(*)')
          .eq('user_id', userId)
          .order('created_at')
          .limit(1)
          .maybeSingle();
      final business = row?['business'];
      if (business is! Map<String, dynamic>) return null;
      return Business.fromJson(business);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<Business> createBusiness({
    required String name,
    String currencyCode = 'NGN',
    String? phone,
    String? email,
    String? address,
  }) async {
    try {
      final result = await _client.rpc<Map<String, dynamic>>(
        'create_business',
        params: {
          'p_name': name,
          'p_currency_code': currencyCode,
          'p_phone': phone,
          'p_email': email,
          'p_address': address,
        },
      );
      return Business.fromJson(result);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<Business> updateBusiness(Business business) async {
    try {
      final row = await _client
          .from('businesses')
          .update({
            'name': business.name,
            'currency_code': business.currencyCode,
            'phone': business.phone,
            'email': business.email,
            'address': business.address,
          })
          .eq('id', business.id)
          .select()
          .single();
      return Business.fromJson(row);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }
}

class SupabaseProfileRepository implements ProfileRepository {
  const SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<UserProfile?> getProfile(String userId) async {
    try {
      final row = await _client
          .from('profiles')
          .select('id, full_name, email, phone')
          .eq('id', userId)
          .maybeSingle();
      return row == null ? null : UserProfile.fromJson(row);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    try {
      final row = await _client
          .from('profiles')
          .update({'full_name': profile.fullName, 'phone': profile.phone})
          .eq('id', profile.id)
          .select('id, full_name, email, phone')
          .single();
      return UserProfile.fromJson(row);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }
}
