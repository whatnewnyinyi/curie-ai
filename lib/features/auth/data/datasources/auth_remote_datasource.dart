import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';

/// Remote data source for authentication operations using Supabase
abstract class AuthRemoteDataSource {
  /// Get current user
  Future<UserModel?> getCurrentUser();

  /// Stream of auth state changes
  Stream<UserModel?> get authStateChanges;

  /// Sign in with email and password
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  });

  /// Sign up with email and password
  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  });

  /// Sign out
  Future<void> signOut();

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email);

  /// Update user profile
  Future<UserModel> updateProfile({
    String? displayName,
    String? photoUrl,
  });

  /// Delete user account
  Future<void> deleteAccount();

  /// Check if email exists
  Future<bool> isEmailRegistered(String email);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient _supabase;

  AuthRemoteDataSourceImpl({
    required SupabaseClient supabase,
  }) : _supabase = supabase;

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      return UserModel(
        id: user.id,
        email: user.email!,
        displayName: user.userMetadata?['display_name'],
        photoUrl: user.userMetadata?['avatar_url'],
        createdAt: DateTime.parse(user.createdAt),
      );
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  @override
  Stream<UserModel?> get authStateChanges {
    return _supabase.auth.onAuthStateChange.map((data) {
      final user = data.user;
      if (user == null) return null;

      return UserModel(
        id: user.id,
        email: user.email!,
        displayName: user.userMetadata?['display_name'],
        photoUrl: user.userMetadata?['avatar_url'],
        createdAt: DateTime.parse(user.createdAt),
      );
    });
  }

  @override
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user == null) {
        throw const AuthException(message: 'Sign in failed');
      }

      return UserModel(
        id: user.id,
        email: user.email!,
        displayName: user.userMetadata?['display_name'],
        photoUrl: user.userMetadata?['avatar_url'],
        createdAt: DateTime.parse(user.createdAt),
      );
    } on AuthException catch (e) {
      throw AuthException(message: e.message);
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  @override
  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: displayName != null ? {'display_name': displayName} : null,
      );

      final user = response.user;
      if (user == null) {
        throw const AuthException(message: 'Sign up failed');
      }

      return UserModel(
        id: user.id,
        email: user.email!,
        displayName: user.userMetadata?['display_name'],
        photoUrl: user.userMetadata?['avatar_url'],
        createdAt: DateTime.parse(user.createdAt),
      );
    } on AuthException catch (e) {
      throw AuthException(message: e.message);
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  @override
  Future<UserModel> updateProfile({
    String? displayName,
    String? photoUrl,
  }) async {
    try {
      final Map<String, dynamic> data = {};
      if (displayName != null) data['display_name'] = displayName;
      if (photoUrl != null) data['avatar_url'] = photoUrl;

      final response = await _supabase.auth.updateUser(
        UserAttributes(data: data),
      );

      final user = response.user;
      if (user == null) {
        throw const AuthException(message: 'Update profile failed');
      }

      return UserModel(
        id: user.id,
        email: user.email!,
        displayName: user.userMetadata?['display_name'],
        photoUrl: user.userMetadata?['avatar_url'],
        createdAt: DateTime.parse(user.createdAt),
      );
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  @override
  Future<void> deleteAccount() async {
    // Supabase doesn't allow users to delete themselves via client SDK for security
    // This usually requires a service role or a database function
    throw const AuthException(message: 'Account deletion requires administrative privileges');
  }

  @override
  Future<bool> isEmailRegistered(String email) async {
    // Supabase doesn't provide a direct way to check if email exists for security
    return false;
  }
}
