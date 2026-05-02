import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/auth_service.dart';



// ─────────────────────────────────────────────
// State
// ─────────────────────────────────────────────
class LoginState {
  final bool isLoading;
  final String? error;


  const LoginState({
    this.isLoading = false,
    this.error,

  });

  LoginState copyWith({
    bool? isLoading,
    String? error,

  }) {
    return LoginState(
      isLoading: isLoading ?? this.isLoading,
      error: error,

    );
  }
}

// ─────────────────────────────────────────────
// Controller
// ─────────────────────────────────────────────
class LoginController extends StateNotifier<LoginState> {
  final AuthService _authService;


  LoginController(this._authService, )
      : super(const LoginState()) ;

  // Load saved email and remember me on init


  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _authService.signIn(
        email: email,
        password: password,

      );
      state = state.copyWith(isLoading: false);
      return true;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _authService.getErrorMessage(e.code),
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Something went wrong. Please try again.',
      );
      return false;
    }
  }



  void clearError() {
    state = state.copyWith(error: null);
  }
}

// ─────────────────────────────────────────────
// Provider
// ─────────────────────────────────────────────
final loginControllerProvider =
StateNotifierProvider<LoginController, LoginState>((ref) {
  return LoginController(
    ref.watch(authServiceProvider),

  );
});