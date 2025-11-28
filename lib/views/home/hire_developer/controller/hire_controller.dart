import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lumnaire_app/models/client_model.dart';
import 'package:lumnaire_app/models/developer_model.dart';
import 'package:lumnaire_app/models/hiring_request_model.dart';
import 'package:lumnaire_app/services/auth_service.dart';
import 'package:lumnaire_app/services/client_database_service.dart';
import 'package:lumnaire_app/services/hiring_database_service.dart';
import 'package:lumnaire_app/utils/snackbar_util.dart';

/// Controller for managing hiring form state and submission
class HireController extends GetxController {
  final HiringDatabaseService _hiringService;
  final ClientDatabaseService _clientService;
  final DeveloperModel developer;

  HireController({
    required HiringDatabaseService hiringService,
    required ClientDatabaseService clientService,
    required this.developer,
  }) : _hiringService = hiringService,
       _clientService = clientService;

  // Form field observables
  final projectTitle = ''.obs;
  final projectDescription = ''.obs;
  final budget = ''.obs;
  final startDate = Rx<DateTime?>(null);
  final duration = ''.obs;
  final contactEmail = ''.obs;
  final contactPhone = ''.obs;
  final message = ''.obs;

  // Validation error observables
  final projectTitleError = Rx<String?>(null);
  final projectDescriptionError = Rx<String?>(null);
  final budgetError = Rx<String?>(null);
  final startDateError = Rx<String?>(null);
  final durationError = Rx<String?>(null);
  final contactEmailError = Rx<String?>(null);
  final contactPhoneError = Rx<String?>(null);

  // State observables
  final isLoading = false.obs;
  final isSubmitting = false.obs;
  final errorMessage = Rx<String?>(null);
  final successMessage = Rx<String?>(null);

  // Client data
  final currentClient = Rx<ClientModel?>(null);

  // Duration options
  final List<String> durationOptions = [
    '1 week',
    '2 weeks',
    '1 month',
    '2-3 months',
    '3+ months',
  ];

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
  }

  /// Load current user's email and data
  Future<void> _loadUserData() async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      // Get Supabase user
      final user = AuthService().currentUser;

      if (user != null && user.email != null) {
        contactEmail.value = user.email!;
        debugPrint('✅ Loaded user email: ${user.email}');
      }

      // Try to get client data
      final client = await _clientService.getCurrentClient();
      if (client != null) {
        currentClient.value = client;
        debugPrint('✅ Loaded client data: ${client.email}');
      }
    } catch (e) {
      debugPrint('⚠️ Error loading user data: $e');
      // Don't show error to user, just log it
    } finally {
      isLoading.value = false;
    }
  }

  /// Validate individual field
  void validateField(String fieldName) {
    switch (fieldName) {
      case 'projectTitle':
        projectTitleError.value = HiringRequestModel.validateProjectTitle(
          projectTitle.value,
        );
        break;
      case 'projectDescription':
        projectDescriptionError.value =
            HiringRequestModel.validateProjectDescription(
              projectDescription.value,
            );
        break;
      case 'budget':
        budgetError.value = HiringRequestModel.validateBudget(budget.value);
        break;
      case 'startDate':
        startDateError.value = HiringRequestModel.validateStartDate(
          startDate.value,
        );
        break;
      case 'duration':
        durationError.value = HiringRequestModel.validateDuration(
          duration.value,
        );
        break;
      case 'contactEmail':
        contactEmailError.value = HiringRequestModel.validateEmail(
          contactEmail.value,
        );
        break;
      case 'contactPhone':
        contactPhoneError.value = HiringRequestModel.validatePhone(
          contactPhone.value,
        );
        break;
    }
  }

  /// Validate all form fields
  bool validateForm() {
    projectTitleError.value = HiringRequestModel.validateProjectTitle(
      projectTitle.value,
    );
    projectDescriptionError.value =
        HiringRequestModel.validateProjectDescription(projectDescription.value);
    budgetError.value = HiringRequestModel.validateBudget(budget.value);
    startDateError.value = HiringRequestModel.validateStartDate(
      startDate.value,
    );
    durationError.value = HiringRequestModel.validateDuration(duration.value);
    contactEmailError.value = HiringRequestModel.validateEmail(
      contactEmail.value,
    );
    contactPhoneError.value = HiringRequestModel.validatePhone(
      contactPhone.value,
    );

    return projectTitleError.value == null &&
        projectDescriptionError.value == null &&
        budgetError.value == null &&
        startDateError.value == null &&
        durationError.value == null &&
        contactEmailError.value == null &&
        contactPhoneError.value == null;
  }

  /// Check if form is valid (for enabling submit button)
  bool get isFormValid {
    return projectTitle.value.trim().isNotEmpty &&
        projectDescription.value.trim().isNotEmpty &&
        budget.value.trim().isNotEmpty &&
        startDate.value != null &&
        duration.value.isNotEmpty &&
        contactEmail.value.trim().isNotEmpty &&
        projectTitleError.value == null &&
        projectDescriptionError.value == null &&
        budgetError.value == null &&
        startDateError.value == null &&
        durationError.value == null &&
        contactEmailError.value == null &&
        contactPhoneError.value == null;
  }

  /// Submit hiring request
  Future<void> submitRequest(BuildContext context) async {
    // Validate form first
    if (!validateForm()) {
      SnackbarUtil.showError(
        message: 'Please fix the errors before submitting',
      );
      return;
    }

    try {
      isSubmitting.value = true;
      errorMessage.value = null;
      successMessage.value = null;

      // Get current client
      final client = currentClient.value;
      if (client == null) {
        throw Exception('Unable to load your profile. Please try again.');
      }

      // Check for existing pending request
      final hasPending = await _hiringService.hasPendingRequest(developer.id);

      if (hasPending) {
        throw Exception(
          'You already have a pending request for this developer',
        );
      }

      // Create hiring request model
      final request = HiringRequestModel(
        id: '', // Will be generated by database
        clientId: client.id,
        developerId: developer.id,
        projectTitle: projectTitle.value.trim(),
        projectDescription: projectDescription.value.trim(),
        budget: budget.value.trim(),
        startDate: startDate.value!,
        duration: duration.value,
        contactEmail: contactEmail.value.trim(),
        contactPhone: contactPhone.value.trim().isEmpty
            ? null
            : contactPhone.value.trim(),
        message: message.value.trim().isEmpty ? null : message.value.trim(),
        status: 'pending',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Submit to database
      final createdRequest = await _hiringService.createHiringRequest(request);

      debugPrint('✅ Hiring request submitted: ${createdRequest.id}');

      // Navigate back first
      Get.back(result: true);

      // Show success message (ScaffoldMessenger is reliable, no delay needed)
      SnackbarUtil.showSuccess(
        message: 'Your hiring request has been submitted successfully!',
        title: 'Request Sent',
      );
    } catch (e) {
      debugPrint('❌ Error submitting request: $e');

      // Show error snackbar
      SnackbarUtil.showError(
        message: e.toString().replaceAll('Exception: ', ''),
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  /// Reset form to initial state
  void resetForm() {
    projectTitle.value = '';
    projectDescription.value = '';
    budget.value = '';
    startDate.value = null;
    duration.value = '';
    contactPhone.value = '';
    message.value = '';

    projectTitleError.value = null;
    projectDescriptionError.value = null;
    budgetError.value = null;
    startDateError.value = null;
    durationError.value = null;
    contactEmailError.value = null;
    contactPhoneError.value = null;

    errorMessage.value = null;
    successMessage.value = null;
  }

  /// Clear error message
  void clearError() {
    errorMessage.value = null;
  }

  /// Clear success message
  void clearSuccess() {
    successMessage.value = null;
  }
}
