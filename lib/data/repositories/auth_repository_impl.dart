import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/env.dart';
import '../../../core/errors/failures.dart';
import '../../../core/utils/error_handler.dart';

class AuthRepositoryImpl {
  final SupabaseClient _supabase;

  AuthRepositoryImpl(this._supabase);

  Future<void> initialize() async {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      anonKey: Env.supabaseAnonKey,
    );
  }

  User? get currentUser => _supabase.auth.currentUser;

  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    print('🔐 [AUTH_REPO] signUp called for email: $email');
    try {
      await _supabase.auth.signUp(
        email: email,
        password: password,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          print('❌ [AUTH_REPO] SignUp timeout after 30 seconds');
          throw AuthenticationFailure('Connection timeout. Please check your internet connection and try again.');
        },
      );
      print('🔐 [AUTH_REPO] signUp successful');
    } catch (e) {
      print('❌ [AUTH_REPO] signUp failed: $e');
      
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('socketexception') || 
          errorString.contains('failed host lookup') ||
          errorString.contains('network') ||
          errorString.contains('connection')) {
        throw AuthenticationFailure(
          'Network error: Unable to connect to the server. Please check your internet connection.',
        );
      }
      
      throw AuthenticationFailure(
        ErrorHandler.handleException(e).message,
      );
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    print('🔐 [AUTH_REPO] signIn called for email: $email');
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          print('❌ [AUTH_REPO] SignIn timeout after 30 seconds');
          throw AuthenticationFailure('Connection timeout. Please check your internet connection and try again.');
        },
      );
      print('🔐 [AUTH_REPO] signInWithPassword successful - User: ${response.user?.id}');
      print('🔐 [AUTH_REPO] Session: ${response.session != null ? "exists" : "null"}');
      print('🔐 [AUTH_REPO] Current user after signIn: ${_supabase.auth.currentUser?.id}');
    } catch (e) {
      print('❌ [AUTH_REPO] signIn failed: $e');
      
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('socketexception') || 
          errorString.contains('failed host lookup') ||
          errorString.contains('network') ||
          errorString.contains('connection')) {
        throw AuthenticationFailure(
          'Network error: Unable to connect to the server. Please check your internet connection.',
        );
      }
      
      throw AuthenticationFailure(
        ErrorHandler.handleException(e).message,
      );
    }
  }

  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      throw AuthenticationFailure(
        ErrorHandler.handleException(e).message,
      );
    }
  }
}
