import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:lumnaire_app/models/review_model.dart';
import 'package:lumnaire_app/models/developer_rating_stats.dart';
import 'package:lumnaire_app/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReviewService {
  SupabaseClient get _supabase => SupabaseService.instance.client;

  /// Fetches all reviews for a specific developer
  /// Returns empty list if no reviews found or on error
  Future<List<ReviewModel>> fetchReviewsForDeveloper(String developerId) async {
    try {
      debugPrint('📖 Fetching reviews for developer: $developerId');

      final response = await _supabase
          .from('reviews')
          .select()
          .eq('developer_id', developerId)
          .order('created_at', ascending: false);

      debugPrint('✅ Fetched ${(response as List).length} reviews');

      return (response as List)
          .map((json) => ReviewModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      // Database-specific errors (e.g., table doesn't exist, RLS policy issues)
      debugPrint('❌ Database error fetching reviews: ${e.message}');
      debugPrint('   Code: ${e.code}, Details: ${e.details}');
      return []; // Return empty list instead of throwing
    } on FormatException catch (e) {
      // JSON parsing errors
      debugPrint('❌ Format error parsing reviews: $e');
      return [];
    } on SocketException {
      // Network connectivity issues
      debugPrint('❌ Network error: No internet connection');
      return [];
    } on TimeoutException {
      // Request timeout
      debugPrint('❌ Request timed out while fetching reviews');
      return [];
    } catch (e) {
      // Unexpected errors
      debugPrint('❌ Unexpected error fetching reviews: $e');
      return [];
    }
  }

  /// Gets the distribution of ratings (1-5 stars) for a developer
  /// Returns a map with star counts: {1: count, 2: count, ..., 5: count}
  Future<Map<int, int>> getRatingDistribution(String developerId) async {
    try {
      debugPrint(
        '📊 Calculating rating distribution for developer: $developerId',
      );

      final reviews = await fetchReviewsForDeveloper(developerId);

      // Initialize distribution map with all star ratings
      final distribution = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};

      // Count each rating
      for (var review in reviews) {
        if (review.rating >= 1 && review.rating <= 5) {
          distribution[review.rating] = (distribution[review.rating] ?? 0) + 1;
        }
      }

      debugPrint('✅ Rating distribution: $distribution');
      return distribution;
    } catch (e) {
      debugPrint('❌ Error calculating rating distribution: $e');
      // Return empty distribution on error
      return {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    }
  }

  /// Gets the average rating for a developer
  /// Returns 0.0 if no reviews exist
  Future<double> getAverageRating(String developerId) async {
    try {
      final reviews = await fetchReviewsForDeveloper(developerId);

      if (reviews.isEmpty) return 0.0;

      final totalRating = reviews.fold<int>(
        0,
        (sum, review) => sum + review.rating,
      );
      final average = totalRating / reviews.length;

      debugPrint('✅ Average rating: ${average.toStringAsFixed(1)}');
      return average;
    } catch (e) {
      debugPrint('❌ Error calculating average rating: $e');
      return 0.0;
    }
  }

  /// Gets the total number of reviews for a developer
  Future<int> getReviewCount(String developerId) async {
    try {
      final reviews = await fetchReviewsForDeveloper(developerId);
      return reviews.length;
    } catch (e) {
      debugPrint('❌ Error getting review count: $e');
      return 0;
    }
  }

  /// Gets complete rating statistics for a developer
  Future<DeveloperRatingStats> getDeveloperRatingStats(
    String developerId,
  ) async {
    try {
      final reviews = await fetchReviewsForDeveloper(developerId);

      if (reviews.isEmpty) {
        return DeveloperRatingStats.empty(developerId);
      }

      // Calculate average
      final totalRating = reviews.fold<int>(0, (sum, r) => sum + r.rating);
      final average = totalRating / reviews.length;

      // Calculate distribution
      final distribution = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
      for (var review in reviews) {
        if (review.rating >= 1 && review.rating <= 5) {
          distribution[review.rating] = (distribution[review.rating] ?? 0) + 1;
        }
      }

      return DeveloperRatingStats(
        developerId: developerId,
        averageRating: average,
        reviewCount: reviews.length,
        ratingDistribution: distribution,
      );
    } catch (e) {
      debugPrint('❌ Error getting rating stats: $e');
      return DeveloperRatingStats.empty(developerId);
    }
  }

  /// Gets rating stats for multiple developers (optimized batch fetch)
  Future<Map<String, DeveloperRatingStats>> getBatchRatingStats(
    List<String> developerIds,
  ) async {
    if (developerIds.isEmpty) return {};

    try {
      // Fetch all reviews for these developers in one query
      final response = await _supabase
          .from('reviews')
          .select()
          .filter('developer_id', 'in', developerIds);

      final allReviews = (response as List)
          .map((json) => ReviewModel.fromJson(json))
          .toList();

      final statsMap = <String, DeveloperRatingStats>{};

      // Initialize empty stats for all requested developers
      for (var id in developerIds) {
        statsMap[id] = DeveloperRatingStats.empty(id);
      }

      // Group reviews by developer
      final reviewsByDev = <String, List<ReviewModel>>{};
      for (var review in allReviews) {
        if (!reviewsByDev.containsKey(review.developerId)) {
          reviewsByDev[review.developerId] = [];
        }
        reviewsByDev[review.developerId]!.add(review);
      }

      // Calculate stats for each developer with reviews
      reviewsByDev.forEach((devId, reviews) {
        final totalRating = reviews.fold<int>(0, (sum, r) => sum + r.rating);
        final average = totalRating / reviews.length;

        final distribution = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
        for (var review in reviews) {
          if (review.rating >= 1 && review.rating <= 5) {
            distribution[review.rating] =
                (distribution[review.rating] ?? 0) + 1;
          }
        }

        statsMap[devId] = DeveloperRatingStats(
          developerId: devId,
          averageRating: average,
          reviewCount: reviews.length,
          ratingDistribution: distribution,
        );
      });

      return statsMap;
    } catch (e) {
      debugPrint('❌ Error batch fetching rating stats: $e');
      return {};
    }
  }

  /// Creates a new review (for future use)
  Future<bool> createReview({
    required String developerId,
    required String reviewerName,
    String? reviewerAvatarUrl,
    required int rating,
    required String comment,
    String? projectType,
  }) async {
    try {
      // Validate rating
      if (rating < 1 || rating > 5) {
        debugPrint('❌ Invalid rating: $rating (must be 1-5)');
        return false;
      }

      debugPrint('📝 Creating new review for developer: $developerId');

      await _supabase.from('reviews').insert({
        'developer_id': developerId,
        'reviewer_name': reviewerName,
        if (reviewerAvatarUrl != null) 'reviewer_avatar_url': reviewerAvatarUrl,
        'rating': rating,
        'comment': comment,
        if (projectType != null) 'project_type': projectType,
      });

      debugPrint('✅ Review created successfully');
      return true;
    } on PostgrestException catch (e) {
      debugPrint('❌ Database error creating review: ${e.message}');
      return false;
    } catch (e) {
      debugPrint('❌ Unexpected error creating review: $e');
      return false;
    }
  }
}
