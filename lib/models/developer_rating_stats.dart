class DeveloperRatingStats {
  final String developerId;
  final double averageRating;
  final int reviewCount;
  final Map<int, int> ratingDistribution;

  DeveloperRatingStats({
    required this.developerId,
    required this.averageRating,
    required this.reviewCount,
    required this.ratingDistribution,
  });

  // Computed getters
  bool get hasReviews => reviewCount > 0;
  String get formattedRating => averageRating.toStringAsFixed(1);

  // Factory for empty stats
  factory DeveloperRatingStats.empty(String developerId) {
    return DeveloperRatingStats(
      developerId: developerId,
      averageRating: 0.0,
      reviewCount: 0,
      ratingDistribution: {1: 0, 2: 0, 3: 0, 4: 0, 5: 0},
    );
  }
}
