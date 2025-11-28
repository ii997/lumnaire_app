import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lumnaire_app/constants.dart';
import 'package:lumnaire_app/services/auth_service.dart';
import 'package:lumnaire_app/services/client_database_service.dart';
import 'package:lumnaire_app/services/developer_database_service.dart';
import 'package:lumnaire_app/services/supabase_service.dart';
import 'package:lumnaire_app/views/home/controller/home_controller.dart';
import 'package:lumnaire_app/views/home/developer_info_screen.dart';
import 'package:lumnaire_app/views/home/widgets/developer_card.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize dependencies lazily when screen is displayed
    // This prevents initialization during auth flow
    if (!Get.isRegistered<ClientDatabaseService>()) {
      Get.lazyPut(() => ClientDatabaseService(SupabaseService.instance));
    }
    if (!Get.isRegistered<DeveloperDatabaseService>()) {
      Get.lazyPut(() => DeveloperDatabaseService(SupabaseService.instance));
    }
    if (!Get.isRegistered<HomeController>()) {
      Get.lazyPut<HomeController>(
        () => HomeController(
          Get.find<DeveloperDatabaseService>(),
          Get.find<ClientDatabaseService>(),
        ),
      );
    }

    // Sync user and load data when screen is first displayed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.syncCurrentUser().then((_) {
        if (controller.developers.isEmpty &&
            !controller.isLoading.value &&
            !controller.hasError.value) {
          controller.loadDevelopers();
        }
      });
    });

    return Scaffold(
      backgroundColor: primaryColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: primaryColor,
            elevation: 0,
            floating: true,
            actions: [
              Builder(
                builder: (context) => IconButton(
                  icon: Icon(LucideIcons.logOut400, color: errorColor),
                  onPressed: () async {
                    try {
                      // Sign out from Supabase
                      await AuthService().signOut();
                    } catch (e) {
                      debugPrint('Sign out error: $e');
                    }
                  },
                  tooltip: 'Sign Out',
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: false,
              titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    height: 40,
                    width: 40,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize:
                        MainAxisSize.min, // Add this to prevent overflow
                    children: [
                      Text(
                        'Lumnaire',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Turning innovation into execution.',
                        style: TextStyle(
                          fontSize: 12, // Slightly smaller
                          color: textSecondaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Search Field Section
          SliverToBoxAdapter(
            child: Container(
              color: primaryColor,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Obx(
                () => Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: controller.searchQuery.value.isNotEmpty
                          ? secondaryColor.withOpacity(0.3)
                          : disabledColor.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: TextField(
                    onChanged: controller.updateSearch,
                    style: TextStyle(color: textColor, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search developers...',
                      hintStyle: TextStyle(
                        color: textSecondaryColor,
                        fontSize: 14,
                      ),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(12),
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedSearch01,
                          color: controller.searchQuery.value.isNotEmpty
                              ? secondaryColor
                              : textSecondaryColor,
                          size: 18,
                        ),
                      ),
                      suffixIcon: controller.searchQuery.value.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.close_rounded,
                                color: textSecondaryColor,
                                size: 20,
                              ),
                              onPressed: controller.clearSearch,
                              tooltip: 'Clear',
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Category Selection Section
          SliverToBoxAdapter(
            child: Container(
              color: primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.categories.length,
                  itemBuilder: (context, index) {
                    final category = controller.categories[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Obx(() {
                        final isSelected =
                            controller.selectedCategory.value == category.name;
                        return GestureDetector(
                          onTap: () => controller.selectCategory(category.name),
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? secondaryColor
                                  : primaryLightColor,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected
                                    ? secondaryColor
                                    : disabledColor,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isSelected)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: HugeIcon(
                                      icon: HugeIcons
                                          .strokeRoundedCheckmarkBadge02,
                                      size: 18,
                                      color: textColor,
                                    ),
                                  ),
                                HugeIcon(
                                  icon: category.icon,
                                  size: 18,
                                  color: isSelected
                                      ? Colors.white
                                      : secondaryColor,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  category.name,
                                  style: TextStyle(
                                    color: isSelected
                                        ? textColor
                                        : secondaryColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),
            ),
          ),
          // Dynamic content based on state
          Obx(() {
            // Loading State
            if (controller.isLoading.value) {
              return SliverFillRemaining(
                child: Container(
                  color: primaryColor,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        LoadingAnimationWidget.threeRotatingDots(
                          color: secondaryColor,
                          size: 50,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Loading Developers...',
                          style: TextStyle(
                            color: textSecondaryColor,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            // Error State
            if (controller.hasError.value) {
              return SliverFillRemaining(
                child: Container(
                  color: primaryColor,
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedAlert02,
                          size: 64,
                          color: errorColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Oops! Something went wrong',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            controller.errorMessage.value,
                            style: TextStyle(
                              color: textSecondaryColor,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () => controller.retry(),
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: secondaryColor,
                            foregroundColor: primaryColor,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            // Empty State
            if (controller.currentDevelopers.isEmpty) {
              final isSearching = controller.searchQuery.value.isNotEmpty;
              return SliverFillRemaining(
                child: Container(
                  color: primaryColor,
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        HugeIcon(
                          icon: isSearching
                              ? HugeIcons.strokeRoundedSearchList01
                              : HugeIcons.strokeRoundedUserMultiple,
                          size: 64,
                          color: textSecondaryColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isSearching
                              ? 'No Results Found'
                              : 'No Developers Found',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isSearching
                              ? 'Try searching with different keywords'
                              : 'Check back later for available developers',
                          style: TextStyle(
                            color: textSecondaryColor,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (isSearching) ...[
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: controller.clearSearch,
                            icon: const HugeIcon(
                              icon: HugeIcons.strokeRoundedCancel01,
                              size: 18,
                            ),
                            label: const Text('Clear Search'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: secondaryColor,
                              foregroundColor: primaryColor,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }

            // Success State - Show Developer Grid
            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 200,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.7,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  try {
                    final developers = controller.currentDevelopers;
                    if (index >= developers.length) return null;

                    return DeveloperCard(
                      developer: developers[index],
                      ratingStats:
                          controller.developerRatings[developers[index].id],
                      onTap: () {
                        Get.to(
                          () =>
                              DeveloperInfoScreen(developer: developers[index]),
                        );
                      },
                    );
                  } catch (e) {
                    debugPrint('Error building card at index $index: $e');
                    return _ErrorCard(error: e.toString());
                  }
                }, childCount: controller.currentDevelopers.length),
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Error card widget for individual card failures
class _ErrorCard extends StatelessWidget {
  final String error;

  const _ErrorCard({required this.error});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor, // Match developer card color
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: errorColor, width: 1),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline_rounded, color: errorColor, size: 32),
              const SizedBox(height: 8),
              Text(
                'Failed to load',
                style: TextStyle(
                  color: errorColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
