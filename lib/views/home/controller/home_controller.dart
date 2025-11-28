import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:lumnaire_app/models/developer_model.dart';
import 'package:lumnaire_app/models/developer_rating_stats.dart';
import 'package:lumnaire_app/services/client_database_service.dart';
import 'package:lumnaire_app/services/developer_database_service.dart';
import 'package:lumnaire_app/services/review_service.dart';

class CategoryModel {
  final String name;
  final dynamic icon; // HugeIcons type

  CategoryModel({required this.name, required this.icon});
}

class HomeController extends GetxController {
  final DeveloperDatabaseService _dbService;
  final ClientDatabaseService _clientService;

  HomeController(this._dbService, this._clientService);

  /// Sync current Supabase user to database
  Future<void> syncCurrentUser() async {
    try {
      await _clientService.syncUser();
    } catch (e) {
      debugPrint('Error syncing user: $e');
    }
  }

  final categories = [
    CategoryModel(name: 'Developers', icon: HugeIcons.strokeRoundedRocket),
    CategoryModel(name: 'Products', icon: HugeIcons.strokeRoundedShoppingBag01),
    CategoryModel(name: 'Consultation', icon: HugeIcons.strokeRoundedUser02),
  ];

  final selectedCategory = 'Developers'.obs;
  final searchQuery = ''.obs;

  // State management
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final hasError = false.obs;

  // Developer data
  final developers = <DeveloperModel>[].obs;
  final developerRatings = <String, DeveloperRatingStats>{}.obs;
  final ReviewService _reviewService = ReviewService();

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  void updateSearch(String query) {
    searchQuery.value = query;
  }

  void clearSearch() {
    searchQuery.value = '';
  }

  /// Load developers data with error handling
  Future<void> loadDevelopers() async {
    try {
      isLoading.value = true;
      hasError.value = false;
      errorMessage.value = '';

      // Fetch from Supabase
      final fetchedDevelopers = await _dbService.fetchDevelopers();
      developers.assignAll(fetchedDevelopers);

      // Load ratings
      await _loadRatings();

      if (developers.isEmpty) {
        // Optional: Load mock data if DB is empty (for testing)
        // _loadMockData();
      }
    } on TimeoutException catch (e) {
      hasError.value = true;
      errorMessage.value = 'Request timed out. Please check your connection.';
      debugPrint('Timeout error: $e');
    } catch (e) {
      hasError.value = true;
      errorMessage.value = 'Failed to load developers: ${e.toString()}';
      debugPrint('Error loading developers: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Load ratings for all developers
  Future<void> _loadRatings() async {
    try {
      if (developers.isEmpty) return;

      final developerIds = developers.map((d) => d.id).toList();
      final stats = await _reviewService.getBatchRatingStats(developerIds);
      developerRatings.assignAll(stats);
    } catch (e) {
      debugPrint('Error loading ratings: $e');
      // Don't fail the whole load if ratings fail
    }
  }

  /// Retry loading developers
  Future<void> retry() async {
    await loadDevelopers();
  }

  /// Get current items based on selected category and search query
  List<DeveloperModel> get currentDevelopers {
    try {
      if (selectedCategory.value == 'Developers') {
        // If no search query, return all developers
        if (searchQuery.value.isEmpty) {
          return developers;
        }

        // Filter developers by search query
        final query = searchQuery.value.toLowerCase();
        return developers.where((dev) {
          final nameMatch = dev.name.toLowerCase().contains(query);
          final jobtitleMatch = dev.title.toLowerCase().contains(query);
          final skillsMatch = dev.skills.any(
            (skill) => skill.toLowerCase().contains(query),
          );
          return nameMatch || jobtitleMatch || skillsMatch;
        }).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error getting current developers: $e');
      return [];
    }
  }
}
