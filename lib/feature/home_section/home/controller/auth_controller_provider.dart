import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../core/services/auth_service.dart';
import 'note_controller.dart';

final authControllerProvider =
StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
  return AuthController(ref);
});

class AuthController extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  AuthController(this.ref) : super(const AsyncData(null));

  Future<void> signOut() async {
    state = const AsyncLoading();

    try {
      await ref.read(authServiceProvider).signOut();
      // Invalidate so next user starts fresh
      ref.invalidate(notesProvider);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}