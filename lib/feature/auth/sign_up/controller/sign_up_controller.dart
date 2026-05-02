import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/auth_service.dart';

class SignUpState {
  final bool isLoading;
  final String? error;

  const SignUpState({this.isLoading = false, this.error});

  SignUpState copyWith({bool? isLoading, String? error}) {
    return SignUpState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class SignUpController extends StateNotifier<SignUpState> {
  final AuthService _authService;

  SignUpController(this._authService) : super(const SignUpState());

  Future<bool> signUp({required String name, required String email,required String password}) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _authService.signUp(
          name: name, email: email, password: password);
      // Invalidate so next user starts fresh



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
        error: "Something went wrong",
      );
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider
final signUpControllerProvider =
StateNotifierProvider<SignUpController, SignUpState>((ref) {
  return SignUpController(ref.watch(authServiceProvider));
});