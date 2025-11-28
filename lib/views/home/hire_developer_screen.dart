import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lumnaire_app/constants.dart';
import 'package:lumnaire_app/models/developer_model.dart';
import 'package:lumnaire_app/models/developer_rating_stats.dart';
import 'package:lumnaire_app/services/client_database_service.dart';
import 'package:lumnaire_app/services/hiring_database_service.dart';
import 'package:lumnaire_app/services/supabase_service.dart';
import 'package:lumnaire_app/views/home/hire_developer/controller/hire_controller.dart';

class HireDeveloperScreen extends StatefulWidget {
  final DeveloperModel developer;
  final DeveloperRatingStats? ratingStats;

  const HireDeveloperScreen({
    super.key,
    required this.developer,
    this.ratingStats,
  });

  @override
  State<HireDeveloperScreen> createState() => _HireDeveloperScreenState();
}

class _HireDeveloperScreenState extends State<HireDeveloperScreen> {
  // Text editing controllers
  late final TextEditingController projectTitleController;
  late final TextEditingController projectDescriptionController;
  late final TextEditingController budgetController;
  late final TextEditingController contactEmailController;
  late final TextEditingController contactPhoneController;
  late final TextEditingController messageController;

  late final HireController controller;

  @override
  void initState() {
    super.initState();

    // Initialize dependencies
    if (!Get.isRegistered<HiringDatabaseService>()) {
      Get.lazyPut(() => HiringDatabaseService(SupabaseService.instance));
    }
    if (!Get.isRegistered<ClientDatabaseService>()) {
      Get.lazyPut(() => ClientDatabaseService(SupabaseService.instance));
    }

    // Create controller with dependencies
    controller = Get.put(
      HireController(
        hiringService: Get.find<HiringDatabaseService>(),
        clientService: Get.find<ClientDatabaseService>(),
        developer: widget.developer,
      ),
      tag: widget.developer.id,
    );

    // Initialize text controllers
    projectTitleController = TextEditingController();
    projectDescriptionController = TextEditingController();
    budgetController = TextEditingController();
    contactEmailController = TextEditingController();
    contactPhoneController = TextEditingController();
    messageController = TextEditingController();

    // Listen to controller changes and update text fields
    ever(controller.projectTitle, (value) {
      if (projectTitleController.text != value) {
        projectTitleController.text = value;
      }
    });
    ever(controller.projectDescription, (value) {
      if (projectDescriptionController.text != value) {
        projectDescriptionController.text = value;
      }
    });
    ever(controller.budget, (value) {
      if (budgetController.text != value) {
        budgetController.text = value;
      }
    });
    ever(controller.contactEmail, (value) {
      if (contactEmailController.text != value) {
        contactEmailController.text = value;
      }
    });
    ever(controller.contactPhone, (value) {
      if (contactPhoneController.text != value) {
        contactPhoneController.text = value;
      }
    });
    ever(controller.message, (value) {
      if (messageController.text != value) {
        messageController.text = value;
      }
    });
  }

  @override
  void dispose() {
    // Dispose text controllers
    projectTitleController.dispose();
    projectDescriptionController.dispose();
    budgetController.dispose();
    contactEmailController.dispose();
    contactPhoneController.dispose();
    messageController.dispose();

    // Remove GetX controller
    Get.delete<HireController>(tag: widget.developer.id);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: HugeIcon(
            icon: HugeIcons.strokeRoundedArrowLeft01,
            color: textColor,
          ),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Hire Developer',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Obx(() {
        // Show loading state while fetching user data
        if (controller.isLoading.value) {
          return Center(
            child: LoadingAnimationWidget.threeRotatingDots(
              color: secondaryColor,
              size: 50,
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Developer Summary Card
              _buildDeveloperCard(),
              const SizedBox(height: 24),

              // Form Title
              Text(
                'Project Details',
                style: TextStyle(
                  color: textColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Project Title Field
              _buildTextField(
                label: 'Project Title',
                hint: 'e.g., E-commerce Mobile App',
                controller: projectTitleController,
                onChanged: (value) {
                  controller.projectTitle.value = value;
                  controller.validateField('projectTitle');
                },
                errorText: controller.projectTitleError.value,
                maxLength: 100,
              ),
              const SizedBox(height: 16),

              // Project Description Field
              _buildTextField(
                label: 'Project Description',
                hint: 'Describe your project requirements...',
                controller: projectDescriptionController,
                onChanged: (value) {
                  controller.projectDescription.value = value;
                  controller.validateField('projectDescription');
                },
                errorText: controller.projectDescriptionError.value,
                maxLines: 5,
                maxLength: 500,
              ),
              const SizedBox(height: 16),

              // Budget Field
              _buildTextField(
                label: 'Budget',
                hint: 'e.g., \$5000',
                controller: budgetController,
                onChanged: (value) {
                  controller.budget.value = value;
                  controller.validateField('budget');
                },
                errorText: controller.budgetError.value,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24),

              // Timeline Section
              Text(
                'Timeline',
                style: TextStyle(
                  color: textColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Start Date Picker
              _buildDatePicker(context, controller),
              const SizedBox(height: 16),

              // Duration Dropdown
              _buildDurationDropdown(controller),
              const SizedBox(height: 24),

              // Contact Section
              Text(
                'Contact Information',
                style: TextStyle(
                  color: textColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Email Field
              _buildTextField(
                label: 'Email',
                hint: 'your@email.com',
                controller: contactEmailController,
                onChanged: (value) {
                  controller.contactEmail.value = value;
                  controller.validateField('contactEmail');
                },
                errorText: controller.contactEmailError.value,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),

              // Phone Field (Optional)
              _buildTextField(
                label: 'Phone (Optional)',
                hint: '+1 234 567 8900',
                controller: contactPhoneController,
                onChanged: (value) {
                  controller.contactPhone.value = value;
                  controller.validateField('contactPhone');
                },
                errorText: controller.contactPhoneError.value,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 24),

              // Additional Message Section
              Text(
                'Additional Information',
                style: TextStyle(
                  color: textColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Message Field
              _buildTextField(
                label: 'Message to Developer (Optional)',
                hint: 'Any additional details or questions...',
                controller: messageController,
                onChanged: (value) {
                  controller.message.value = value;
                },
                maxLines: 4,
              ),
              const SizedBox(height: 32),

              // Submit Button
              _buildSubmitButton(context, controller),
              const SizedBox(height: 20),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildDeveloperCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: secondaryColor, width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Image.network(
                widget.developer.avatarAssetPath,
                height: 60,
                width: 60,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 60,
                    width: 60,
                    decoration: BoxDecoration(
                      color: disabledColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person,
                      size: 30,
                      color: textSecondaryColor,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.developer.name,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.developer.title,
                  style: TextStyle(color: secondaryColor, fontSize: 14),
                ),
                const SizedBox(height: 4),
                if (widget.ratingStats != null &&
                    widget.ratingStats!.hasReviews)
                  Row(
                    children: [
                      Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.ratingStats!.formattedRating} (${widget.ratingStats!.reviewCount} reviews)',
                        style: TextStyle(
                          color: textSecondaryColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required Function(String) onChanged,
    String? errorText,
    int maxLines = 1,
    int? maxLength,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: textSecondaryColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: surfaceElevatedColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: errorText != null ? errorColor : borderColor,
              width: errorText != null ? 2 : 1,
            ),
          ),
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            maxLines: maxLines,
            maxLength: maxLength,
            keyboardType: keyboardType,
            style: TextStyle(color: textColor, fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: textTertiaryColor, fontSize: 14),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
              counterStyle: TextStyle(color: textSecondaryColor, fontSize: 12),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              errorText,
              style: TextStyle(color: errorColor, fontSize: 12),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDatePicker(BuildContext context, HireController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Start Date',
          style: TextStyle(
            color: textSecondaryColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Obx(() {
          final hasError = controller.startDateError.value != null;
          return InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: controller.startDate.value ?? DateTime.now(),
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
                builder: (context, child) {
                  return Theme(
                    data: ThemeData.dark().copyWith(
                      colorScheme: ColorScheme.dark(
                        primary: secondaryColor,
                        onPrimary: primaryColor,
                        surface: surfaceColor,
                        onSurface: textColor,
                      ),
                      dialogTheme: DialogThemeData(
                        backgroundColor: surfaceColor,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (picked != null) {
                controller.startDate.value = picked;
                controller.validateField('startDate');
              }
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surfaceElevatedColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: hasError ? errorColor : borderColor,
                  width: hasError ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedCalendar03,
                    color: hasError ? errorColor : textSecondaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      controller.startDate.value != null
                          ? '${controller.startDate.value!.day}/${controller.startDate.value!.month}/${controller.startDate.value!.year}'
                          : 'Select start date',
                      style: TextStyle(
                        color: controller.startDate.value != null
                            ? textColor
                            : textTertiaryColor,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down_rounded,
                    color: textSecondaryColor,
                  ),
                ],
              ),
            ),
          );
        }),
        Obx(() {
          if (controller.startDateError.value != null) {
            return Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: Text(
                controller.startDateError.value!,
                style: TextStyle(color: errorColor, fontSize: 12),
              ),
            );
          }
          return const SizedBox.shrink();
        }),
      ],
    );
  }

  Widget _buildDurationDropdown(HireController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Project Duration',
          style: TextStyle(
            color: textSecondaryColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Obx(() {
          final hasError = controller.durationError.value != null;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: surfaceElevatedColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasError ? errorColor : borderColor,
                width: hasError ? 2 : 1,
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: controller.duration.value.isEmpty
                    ? null
                    : controller.duration.value,
                hint: Text(
                  'Select duration',
                  style: TextStyle(color: textTertiaryColor, fontSize: 14),
                ),
                isExpanded: true,
                icon: Icon(
                  Icons.arrow_drop_down_rounded,
                  color: textSecondaryColor,
                ),
                dropdownColor: surfaceColor,
                style: TextStyle(color: textColor, fontSize: 14),
                items: controller.durationOptions.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    controller.duration.value = newValue;
                    controller.validateField('duration');
                  }
                },
              ),
            ),
          );
        }),
        Obx(() {
          if (controller.durationError.value != null) {
            return Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: Text(
                controller.durationError.value!,
                style: TextStyle(color: errorColor, fontSize: 12),
              ),
            );
          }
          return const SizedBox.shrink();
        }),
      ],
    );
  }

  Widget _buildSubmitButton(BuildContext context, HireController controller) {
    return Obx(() {
      final isValid = controller.isFormValid;
      final isSubmitting = controller.isSubmitting.value;

      return SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: (isValid && !isSubmitting)
              ? () => controller.submitRequest(context)
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: secondaryColor,
            foregroundColor: textColor,
            disabledBackgroundColor: disabledColor,
            disabledForegroundColor: disabledForegroundColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            elevation: isValid ? 4 : 0,
          ),
          child: isSubmitting
              ? LoadingAnimationWidget.threeRotatingDots(
                  color: textColor,
                  size: 24,
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedSent,
                      size: 20,
                      color: isValid ? textColor : disabledForegroundColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Submit Request',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
        ),
      );
    });
  }
}
