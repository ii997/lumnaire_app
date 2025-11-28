class ReviewModel {
  final String id;
  final String developerId;
  final String reviewerName;
  final String? reviewerAvatarUrl;
  final int rating; // 1-5 stars
  final String comment;
  final String? projectType;
  final int helpfulCount;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.developerId,
    required this.reviewerName,
    this.reviewerAvatarUrl,
    required this.rating,
    required this.comment,
    this.projectType,
    this.helpfulCount = 0,
    required this.createdAt,
  }) : assert(rating >= 1 && rating <= 5, 'Rating must be between 1 and 5');

  // Factory constructor with error handling
  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    try {
      final rating = (json['rating'] as num?)?.toInt() ?? 3;

      // Validate rating is in range
      if (rating < 1 || rating > 5) {
        throw FormatException('Rating must be between 1 and 5, got: $rating');
      }

      return ReviewModel(
        id: json['id']?.toString() ?? '',
        developerId: json['developer_id']?.toString() ?? '',
        reviewerName: json['reviewer_name']?.toString() ?? 'Anonymous',
        reviewerAvatarUrl: json['reviewer_avatar_url']?.toString(),
        rating: rating,
        comment: json['comment']?.toString() ?? '',
        projectType: json['project_type']?.toString(),
        helpfulCount: (json['helpful_count'] as num?)?.toInt() ?? 0,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'])
            : DateTime.now(),
      );
    } catch (e) {
      throw FormatException('Failed to parse ReviewModel: $e');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'developer_id': developerId,
      'reviewer_name': reviewerName,
      if (reviewerAvatarUrl != null) 'reviewer_avatar_url': reviewerAvatarUrl,
      'rating': rating,
      'comment': comment,
      if (projectType != null) 'project_type': projectType,
      'helpful_count': helpfulCount,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Helper to get relative time (e.g., "2 days ago")
  String getRelativeTime() {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return '$years ${years == 1 ? 'year' : 'years'} ago';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else {
      return 'Just now';
    }
  }
}
