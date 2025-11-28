import 'package:flutter/material.dart';
import 'package:lumnaire_app/constants.dart';
import 'package:lumnaire_app/models/developer_model.dart';
import 'package:lumnaire_app/models/developer_rating_stats.dart';

class DeveloperCard extends StatelessWidget {
  final DeveloperModel developer;
  final DeveloperRatingStats? ratingStats;
  final VoidCallback onTap;

  const DeveloperCard({
    super.key,
    required this.developer,
    this.ratingStats,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive padding based on card width
        final horizontalPadding = constraints.maxWidth > 180 ? 12.0 : 8.0;
        final avatarSize = constraints.maxWidth > 180 ? 80.0 : 60.0;

        return GestureDetector(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: developer.isAvailable
                    ? surfaceElevatedColor
                    : errorColor.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Avatar Section
                _buildAvatarSection(avatarSize),

                // Developer Info Section
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 8),

                        // Name (Primary Text)
                        _buildNameText(),

                        const SizedBox(height: 4),

                        // Title (Secondary Text)
                        _buildTitleText(),

                        const SizedBox(height: 8),

                        // Skills Section
                        _buildSkillsSection(),

                        const Spacer(),

                        // Rating Section
                        _buildBottomSection(),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Avatar section with error handling
  Widget _buildAvatarSection(double avatarSize) {
    return Stack(
      children: [
        // Avatar
        Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(avatarSize / 2),
              child: Image.network(
                developer.avatarAssetPath,
                height: avatarSize,
                width: avatarSize,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback UI for image loading errors
                  return Container(
                    height: avatarSize,
                    width: avatarSize,
                    decoration: BoxDecoration(
                      color: disabledColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person,
                      size: avatarSize / 2,
                      color: textSecondaryColor,
                    ),
                  );
                },
              ),
            ),
          ),
        ),

        // Availability Badge
        if (!developer.isAvailable)
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: errorColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Busy',
                style: TextStyle(
                  color: textWhiteColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Name text with overflow handling (Primary - Largest)
  Widget _buildNameText() {
    return Text(
      developer.name,
      style: TextStyle(
        color: textColor,
        fontSize: 16,
        fontWeight: FontWeight.bold,
        height: 1.2,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// Title text with overflow handling (Secondary - Medium)
  Widget _buildTitleText() {
    return Text(
      developer.title,
      style: TextStyle(color: textSecondaryColor, fontSize: 12, height: 1.3),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// Skills chips section with overflow handling
  Widget _buildSkillsSection() {
    // Show maximum 2 skills to prevent overflow
    final displaySkills = developer.skills.take(2).toList();
    final hasMoreSkills = developer.skills.length > 2;

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        ...displaySkills.map((skill) => _buildSkillChip(skill)),
        if (hasMoreSkills) _buildMoreSkillsChip(developer.skills.length - 2),
      ],
    );
  }

  /// Individual skill chip
  Widget _buildSkillChip(String skill) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: secondaryColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: secondaryColor.withOpacity(0.3), width: 0.5),
      ),
      child: Text(
        skill,
        style: TextStyle(
          color: secondaryColor,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// "+X more" chip for additional skills
  Widget _buildMoreSkillsChip(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: disabledColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '+$count',
        style: TextStyle(
          color: textSecondaryColor,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// Bottom section with rating only
  Widget _buildBottomSection() {
    if (ratingStats == null || !ratingStats!.hasReviews) {
      return Row(
        children: [
          Icon(Icons.star_outline_rounded, color: textSecondaryColor, size: 16),
          const SizedBox(width: 4),
          Text(
            'No reviews yet',
            style: TextStyle(color: textSecondaryColor, fontSize: 11),
          ),
        ],
      );
    }

    return Row(
      children: [
        Icon(Icons.star_rounded, color: Colors.amber, size: 16),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            '${ratingStats!.formattedRating} (${ratingStats!.reviewCount})',
            style: TextStyle(color: textColor, fontSize: 11),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
