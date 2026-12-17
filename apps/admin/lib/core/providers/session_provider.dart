import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/admin_models.dart';
import '../../services/admin_repository.dart';
import '../../services/supabase_config.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository();
});

final authStateProvider = StreamProvider<AuthState>((ref) {
  return SupabaseConfig.client.auth.onAuthStateChange;
});

class SessionController extends AsyncNotifier<AdminProfile?> {
  bool _loggingIn = false;

  @override
  Future<AdminProfile?> build() async {
    ref.listen(authStateProvider, (_, next) {
      next.whenData((auth) {
        if (auth.event == AuthChangeEvent.signedOut) {
          state = const AsyncData(null);
        } else if (auth.event == AuthChangeEvent.signedIn && !_loggingIn) {
          refresh();
        }
      });
    });
    return _load();
  }

  Future<AdminProfile?> _load() async {
    final admin = await ref.read(adminRepositoryProvider).fetchCurrentAdmin();
    if (admin == null &&
        !_loggingIn &&
        SupabaseConfig.client.auth.currentUser != null) {
      await SupabaseConfig.client.auth.signOut();
    }
    return admin;
  }

  Future<void> refresh() async {
    final next = await AsyncValue.guard(_load);
    if (!_loggingIn) state = next;
  }

  Future<void> login(String email, String password) async {
    final auth = SupabaseConfig.client.auth;
    _loggingIn = true;
    try {
      await auth.signInWithPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      final admin = await ref.read(adminRepositoryProvider).fetchCurrentAdmin();
      if (admin == null) {
        throw Exception('This account is not an active system administrator.');
      }
      state = AsyncData(admin);
    } catch (_) {
      if (auth.currentSession != null) {
        try {
          await auth.signOut();
        } catch (_) {
          // Keep the original login error
        }
      }
      rethrow;
    } finally {
      _loggingIn = false;
    }
  }

  Future<void> logout() async {
    await SupabaseConfig.client.auth.signOut();
    state = const AsyncData(null);
  }

  bool get isVerifiedAdmin => state.asData?.value != null;
}

final sessionProvider =
    AsyncNotifierProvider<SessionController, AdminProfile?>(
  SessionController.new,
);
