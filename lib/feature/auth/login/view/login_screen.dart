import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/utils/constants/app_sizer.dart';
import '../../../../route/route_helper.dart';
import '../controller/login_controller.dart';


class LoginScreen extends HookConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Hooks for controllers
    final formKey = useMemoized(() => GlobalKey<FormState>());
    final emailController = useTextEditingController();
    final passwordController = useTextEditingController();
    final obscurePassword = useState(true);

    // Animation hooks
    final animController = useAnimationController(
      duration: const Duration(milliseconds: 800),
    )..forward();
    final fadeAnim = useAnimation(
      CurvedAnimation(parent: animController, curve: Curves.easeOut),
    );
    final slideAnim = useAnimation(
      Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
        CurvedAnimation(parent: animController, curve: Curves.easeOut),
      ),
    );

    // Riverpod state
    final loginState = ref.watch(loginControllerProvider);
    final loginController = ref.read(loginControllerProvider.notifier);


    Future<void> signIn() async {
      if (!formKey.currentState!.validate()) return;
      final success = await loginController.login(
        email: emailController.text,
        password: passwordController.text,
      );
      if (success && context.mounted) {
        context.go(AppRoutes.home);
      }
    }



    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 24.h),
          child: FadeTransition(
            opacity: AlwaysStoppedAnimation(fadeAnim),
            child: SlideTransition(
              position: AlwaysStoppedAnimation(slideAnim),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 40.h),
                    _buildLogo(),
                     SizedBox(height: 40.h),
                    Text(
                      'Welcome Back',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32.sp,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Sign in to continue',
                      style: TextStyle(color: Color(0xFF8A8A9A), fontSize: 16.sp),
                    ),
                    SizedBox(height: 48.h),

                    // Error message
                    if (loginState.error != null) ...[
                      _buildErrorBanner(loginState.error!),
                      SizedBox(height: 20.h),
                    ],

                    // Email
                    _buildLabel('Email Address'),
                    SizedBox(height: 8.h),
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: TextStyle(color: Colors.white, fontSize: 15.sp),
                      onChanged: (_) => loginController.clearError(),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                            .hasMatch(v.trim())) {
                          return 'Enter a valid email address';
                        }
                        return null;
                      },
                      decoration: _inputDecoration(
                        hint: 'hello@example.com',
                        icon: Icons.email_outlined,
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Password
                    _buildLabel('Password'),
                     SizedBox(height: 8.h),
                    TextFormField(
                      controller: passwordController,
                      obscureText: obscurePassword.value,
                      style:TextStyle(color: Colors.white, fontSize: 15.sp),
                      onChanged: (_) => loginController.clearError(),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Please enter your password';
                        }
                        return null;
                      },
                      decoration: _inputDecoration(
                        hint: 'Enter your password',
                        icon: Icons.lock_outline_rounded,
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscurePassword.value
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: const Color(0xFF8A8A9A),
                            size: 20,
                          ),
                          onPressed: () => obscurePassword.value =
                          !obscurePassword.value,
                        ),
                      ),
                    ),

                    SizedBox(height: 36.h),

                    // Sign In Button
                    _buildGradientButton(
                      label: 'Sign In',
                      isLoading: loginState.isLoading,
                      onTap: signIn,
                    ),
                SizedBox(height: 28.h),

                    // Sign up link
                    _buildBottomLink(
                      context: context,
                      text: "Don't have an account? ",
                      linkText: 'Sign Up',
                      onTap: () => context.go(AppRoutes.signup),
                    ),
                   SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────
// Signup Screen
// ──────────────────────────────────────────────



// ──────────────────────────────────────────────
// Shared UI Helpers
// ──────────────────────────────────────────────

Widget _buildLogo() {
  return Container(
    width: 52.w,
    height: 52.h,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF6C63FF), Color(0xFF3ECFCF)],
      ),
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Icon(Icons.note_alt_rounded, color: Colors.white, size: 28),
  );
}

Widget _buildLabel(String text) {
  return Text(
    text,
    style: TextStyle(
      color: Color(0xFFCCCCDD),
      fontSize: 13.sp,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.3,
    ),
  );
}

Widget _buildErrorBanner(String message) {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFFF4D4D).withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFFF4D4D).withValues(alpha:0.3)),
    ),
    child: Row(
      children: [
        const Icon(Icons.error_outline, color: Color(0xFFFF4D4D), size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style:  TextStyle(color: Color(0xFFFF4D4D), fontSize: 14.sp),
          ),
        ),
      ],
    ),
  );
}

Widget _buildGradientButton({
  required String label,
  required bool isLoading,
  required VoidCallback onTap,
}) {
  return SizedBox(
    width: double.infinity,
    height: 56.h,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFF3ECFCF)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C63FF).withValues(alpha:0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: isLoading
            ?  SizedBox(
          width: 22.w,
          height: 22.h,
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2.5,
          ),
        )
            : Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ),
    ),
  );
}

Widget _buildBottomLink({
  required BuildContext context,
  required String text,
  required String linkText,
  required VoidCallback onTap,
}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(text, style:  TextStyle(color: Color(0xFF8A8A9A), fontSize: 14.sp)),
      GestureDetector(
        onTap: onTap,
        child: Text(
          linkText,
          style:  TextStyle(
            color: Color(0xFF6C63FF),
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

InputDecoration _inputDecoration({
  required String hint,
  required IconData icon,
  Widget? suffixIcon,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: Color(0xFF4A4A5A), fontSize: 15.sp),
    prefixIcon: Icon(icon, color: const Color(0xFF6C63FF), size: 20),
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: const Color(0xFF16161F),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFF2A2A3A)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFF2A2A3A)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFFF4D4D)),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFFF4D4D), width: 1.5),
    ),
    errorStyle:  TextStyle(color: Color(0xFFFF4D4D), fontSize: 12.sp),
    contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
  );
}

