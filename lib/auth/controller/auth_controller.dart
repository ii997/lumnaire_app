import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lumnaire_app/services/auth_service.dart';
import 'package:lumnaire_app/services/client_database_service.dart';
import 'package:lumnaire_app/services/supabase_service.dart';
import 'package:lumnaire_app/utils/snackbar_util.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  // Lazy getter for ClientDatabaseService
  ClientDatabaseService get _clientService {
    if (!Get.isRegistered<ClientDatabaseService>()) {
      return Get.put(ClientDatabaseService(SupabaseService.instance));
    }
    return Get.find<ClientDatabaseService>();
  }

  // Loading states
  final isLoading = false.obs;
  final isSigningIn = false.obs;
  final isSigningUp = false.obs;
  final isSigningInWithGoogle = false.obs;

  // Form controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // Form keys
  final signInFormKey = GlobalKey<FormState>();
  final signUpFormKey = GlobalKey<FormState>();

  // Password visibility
  final isPasswordVisible = false.obs;
  final isConfirmPasswordVisible = false.obs;

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  /// Toggle password visibility
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  /// Toggle confirm password visibility
  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  /// Sign in with email and password
  Future<void> signInWithEmail() async {
    if (!signInFormKey.currentState!.validate()) return;

    try {
      isSigningIn.value = true;

      await _authService.signInWithEmail(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      // Sync user to database
      await _clientService.syncUser();

      SnackbarUtil.showSuccess(
        title: 'Success',
        message: 'Signed in successfully!',
      );

      // Navigation will be handled by auth state listener in main.dart
    } on AuthException catch (e) {
      SnackbarUtil.showError(title: 'Sign In Failed', message: e.message);
    } catch (e) {
      SnackbarUtil.showError(
        title: 'Error',
        message: 'An unexpected error occurred. Please try again.',
      );
    } finally {
      if (!isClosed) isSigningIn.value = false;
    }
  }

  /// Sign up with email and password
  Future<void> signUpWithEmail() async {
    if (!signUpFormKey.currentState!.validate()) return;

    try {
      isSigningUp.value = true;

      await _authService.signUpWithEmail(
        email: emailController.text.trim(),
        password: passwordController.text,
        firstName: firstNameController.text.trim(),
        lastName: lastNameController.text.trim(),
      );

      // Sync user to database
      await _clientService.syncUser();

      SnackbarUtil.showSuccess(
        title: 'Success',
        message: 'Account created successfully!',
      );

      // Navigation will be handled by auth state listener in main.dart
    } on AuthException catch (e) {
      SnackbarUtil.showError(title: 'Sign Up Failed', message: e.message);
    } catch (e) {
      SnackbarUtil.showError(
        title: 'Error',
        message: 'An unexpected error occurred. Please try again.',
      );
    } finally {
      if (!isClosed) isSigningUp.value = false;
    }
  }

  /// Sign in with Google
  Future<void> signInWithGoogle() async {
    try {
      isSigningInWithGoogle.value = true;

      await _authService.signInWithGoogle();

      // Sync user to database
      await _clientService.syncUser();

      SnackbarUtil.showSuccess(
        title: 'Success',
        message: 'Signed in with Google successfully!',
      );

      // Navigation will be handled by auth state listener in main.dart
    } on AuthException catch (e) {
      SnackbarUtil.showError(
        title: 'Google Sign In Failed',
        message: e.message,
      );
    } catch (e) {
      // Check if user cancelled
      if (e.toString().contains('cancelled')) {
        // Don't show error for user cancellation
        return;
      }

      SnackbarUtil.showError(
        title: 'Error',
        message: 'Failed to sign in with Google. Please try again.',
      );
    } finally {
      if (!isClosed) isSigningInWithGoogle.value = false;
    }
  }

  /// Email validator
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Password validator
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  /// Confirm password validator
  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// Name validator
  String? validateName(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    if (value.length < 2) {
      return '$fieldName must be at least 2 characters';
    }
    return null;
  }
}
