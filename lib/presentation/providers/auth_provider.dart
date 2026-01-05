import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../core/config/env.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

final authRepositoryProvider = Provider<AuthRepositoryImpl>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return AuthRepositoryImpl(supabase);
});

final authStateProvider = StreamProvider<AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.authStateChanges;
});

class AuthStateNotifier extends StateNotifier<User?> {
  AuthStateNotifier(this._repository) : super(_repository.currentUser) {
    print('🔐 [AUTH_STATE] AuthStateNotifier initialized - Current user: ${state?.id}');
    _subscribeToAuthChanges();
  }

  final AuthRepositoryImpl _repository;
  StreamSubscription<AuthState>? _authSubscription;

  void _subscribeToAuthChanges() {
    print('🔐 [AUTH_STATE] Subscribing to auth state changes');
    _authSubscription = _repository.authStateChanges.listen((authState) {
      final user = authState.session?.user;
      print('🔐 [AUTH_STATE] Auth state changed - User: ${user?.id}, Event: ${authState.event}');
      if (state?.id != user?.id) {
        state = user;
        print('🔐 [AUTH_STATE] State updated to user: ${user?.id}');
      }
    }, onError: (error) {
      print('❌ [AUTH_STATE] Stream error: $error');
    });
  }

  void refresh() {
    final currentUser = _repository.currentUser;
    print('🔐 [AUTH_STATE] Refreshing auth state - Current user: ${currentUser?.id}');
    if (state?.id != currentUser?.id) {
      state = currentUser;
      print('🔐 [AUTH_STATE] State refreshed to user: ${currentUser?.id}');
    }
  }

  @override
  void dispose() {
    print('🔐 [AUTH_STATE] AuthStateNotifier disposed');
    _authSubscription?.cancel();
    super.dispose();
  }
}

final authStateNotifierProvider =
    StateNotifierProvider<AuthStateNotifier, User?>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthStateNotifier(repository);
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  final user = ref.watch(authStateNotifierProvider);
  return user != null;
});

void refreshAuthState(WidgetRef ref) {
  ref.read(authStateNotifierProvider.notifier).refresh();
}
