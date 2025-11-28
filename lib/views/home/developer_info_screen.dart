import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lumnaire_app/constants.dart';
import 'package:lumnaire_app/models/developer_model.dart';
import 'package:lumnaire_app/models/developer_rating_stats.dart';
import 'package:lumnaire_app/models/review_model.dart';
import 'package:lumnaire_app/services/review_service.dart';
import 'package:lumnaire_app/utils/snackbar_util.dart';
import 'package:lumnaire_app/views/home/hire_developer_screen.dart';

class DeveloperInfoScreen extends StatefulWidget {
  final DeveloperModel developer;

  const DeveloperInfoScreen({super.key, required this.developer});

  @override
  State<DeveloperInfoScreen> createState() => _DeveloperInfoScreenState();
}

class _DeveloperInfoScreenState extends State<DeveloperInfoScreen>
    with SingleTickerProviderStateMixin {
  final ReviewService _reviewService = ReviewService();
  List<ReviewModel> _reviews = [];
  DeveloperRatingStats? _ratingStats;
  bool _isLoadingReviews = false;
  String? _reviewsError;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    setState(() {
      _isLoadingReviews = true;
      _reviewsError = null;
    });

    try {
      final reviews = await _reviewService.fetchReviewsForDeveloper(
        widget.developer.id,
      );
      final stats = await _reviewService.getDeveloperRatingStats(
        widget.developer.id,
      );

      if (mounted) {
        setState(() {
          _reviews = reviews;
          _ratingStats = stats;
          _isLoadingReviews = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _reviewsError = e.toString();
          _isLoadingReviews = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: primaryColor,
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            // Hero Header with Avatar
            SliverAppBar(
              expandedHeight: 300,
              pinned: true,
              backgroundColor: primaryLightColor,
              foregroundColor: textColor,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [primaryLightColor, primaryColor],
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 15),
                      // Avatar with availability badge overlay
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Hero(
                            tag: 'developer_${widget.developer.id}',
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: secondaryColor,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: secondaryColor.withOpacity(0.3),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(60),
                                child: Image.network(
                                  widget.developer.avatarAssetPath,
                                  height: 120,
                                  width: 120,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      height: 120,
                                      width: 120,
                                      decoration: BoxDecoration(
                                        color: disabledColor,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.person,
                                        size: 60,
                                        color: textSecondaryColor,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                          // Availability badge positioned at bottom right
                          Positioned(
                            bottom: 0,
                            right: -5,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: widget.developer.isAvailable
                                    ? successColor
                                    : errorColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: primaryColor,
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: textColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    widget.developer.isAvailable
                                        ? 'Available'
                                        : 'Busy',
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Name
                      Text(
                        widget.developer.name,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      // Title
                      Text(
                        widget.developer.title,
                        style: TextStyle(
                          color: secondaryColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      if (_ratingStats != null && _ratingStats!.hasReviews) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.star_rounded,
                              color: Colors.amber,
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${_ratingStats!.formattedRating} (${_ratingStats!.reviewCount} reviews)',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(56),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: borderColor.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                  ),
                  child: TabBar(
                    indicatorColor: secondaryColor,
                    indicatorWeight: 3,
                    indicatorSize: TabBarIndicatorSize.label,
                    indicatorPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),
                    labelColor: secondaryColor,
                    unselectedLabelColor: textSecondaryColor,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 20),
                    labelStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                    tabs: const [
                      Tab(height: 48, child: Text('Overview')),
                      Tab(height: 48, child: Text('Reviews')),
                    ],
                  ),
                ),
              ),
            ),
          ],
          body: TabBarView(children: [_buildOverviewTab(), _buildReviewsTab()]),
        ),
        floatingActionButton: _buildFloatingContactButton(),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Social Links Section (only show if at least one link exists)
          if (widget.developer.githubUrl != null ||
              widget.developer.linkedinUrl != null ||
              widget.developer.portfolioUrl != null) ...[
            const SizedBox(height: 24),
            _buildSectionTitle('Connect'),
            const SizedBox(height: 12),
            _buildSocialLinks(),
          ],

          const SizedBox(height: 24),

          // Skills Section
          if (widget.developer.skills.isNotEmpty) ...[
            _buildSectionTitle('Skills & Expertise'),
            const SizedBox(height: 12),
            _buildSkillsGrid(),
            const SizedBox(height: 24),
          ],

          // About Section
          _buildSectionTitle('About'),
          const SizedBox(height: 12),
          _buildAboutSection(),
          const SizedBox(height: 80), // Extra space for FAB
        ],
      ),
    );
  }

  Widget _buildReviewsTab() {
    if (_isLoadingReviews) {
      return Center(child: CircularProgressIndicator(color: secondaryColor));
    }

    if (_reviewsError != null) {
      return _buildErrorState(_reviewsError!);
    }

    if (_reviews.isEmpty) {
      return _buildEmptyReviewsState();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Rating Distribution
          if (_ratingStats != null) _buildRatingDistribution(),
          const SizedBox(height: 24),

          // Reviews List
          _buildSectionTitle('Reviews (${_reviews.length})'),
          const SizedBox(height: 12),
          ..._reviews.map(
            (review) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildReviewCard(review),
            ),
          ),
          const SizedBox(height: 80), // Extra space for FAB
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: errorColor),
            const SizedBox(height: 16),
            Text(
              'Failed to load reviews',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Please try again later',
              style: TextStyle(color: textSecondaryColor, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadReviews,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: secondaryColor,
                foregroundColor: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyReviewsState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.rate_review_outlined,
              size: 80,
              color: textSecondaryColor.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No reviews yet',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Be the first to work with ${widget.developer.name.split(' ')[0]}!',
              style: TextStyle(color: textSecondaryColor, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingDistribution() {
    final totalReviews = _reviews.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rating Distribution',
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          // Rating bars (5 to 1 stars)
          for (int star = 5; star >= 1; star--)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildRatingBar(
                star,
                _ratingStats?.ratingDistribution[star] ?? 0,
                totalReviews,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRatingBar(int starCount, int reviewCount, int totalReviews) {
    final percentage = totalReviews > 0 ? reviewCount / totalReviews : 0.0;

    return Row(
      children: [
        Text(
          '$starCount',
          style: TextStyle(
            color: textColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 4),
        Icon(Icons.star, color: Colors.amberAccent, size: 16),
        const SizedBox(width: 12),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percentage,
              backgroundColor: primaryLightColor,
              valueColor: const AlwaysStoppedAnimation(Colors.amberAccent),
              minHeight: 8,
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 30,
          child: Text(
            '$reviewCount',
            style: TextStyle(color: textSecondaryColor, fontSize: 12),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildReviewCard(ReviewModel review) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Reviewer info
          Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 20,
                backgroundColor: primaryLightColor,
                backgroundImage: review.reviewerAvatarUrl != null
                    ? NetworkImage(review.reviewerAvatarUrl!)
                    : null,
                child: review.reviewerAvatarUrl == null
                    ? Icon(Icons.person, color: textSecondaryColor, size: 20)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.reviewerName,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      review.getRelativeTime(),
                      style: TextStyle(color: textSecondaryColor, fontSize: 12),
                    ),
                  ],
                ),
              ),
              // Star rating
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  5,
                  (index) => Icon(
                    index < review.rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: index < review.rating
                        ? Colors.amberAccent
                        : textSecondaryColor,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Project type badge (if exists)
          if (review.projectType != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: secondaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: secondaryColor.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Text(
                review.projectType!,
                style: TextStyle(
                  color: secondaryColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Comment
          Text(
            review.comment,
            style: TextStyle(
              color: textTertiaryColor,
              fontSize: 14,
              height: 1.5,
            ),
          ),

          // Helpful count (if > 0)
          if (review.helpfulCount > 0) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.thumb_up_outlined,
                  size: 14,
                  color: textSecondaryColor,
                ),
                const SizedBox(width: 6),
                Text(
                  '${review.helpfulCount} found this helpful',
                  style: TextStyle(color: textSecondaryColor, fontSize: 12),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: textColor,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildSkillsGrid() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: widget.developer.skills.map((skill) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: secondaryColor.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Text(
            skill,
            style: TextStyle(
              color: secondaryColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAboutSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Text(
        'Experienced ${widget.developer.title.toLowerCase()} with a proven track record of delivering high-quality projects. Passionate about creating innovative solutions and staying up-to-date with the latest technologies.',
        style: TextStyle(color: textTertiaryColor, fontSize: 14, height: 1.6),
      ),
    );
  }

  Widget _buildFloatingContactButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: widget.developer.isAvailable
                  ? secondaryColor.withOpacity(0.3)
                  : Colors.black.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: widget.developer.isAvailable
              ? () async {
                  // Navigate to hire developer screen
                  final result = await Get.to(
                    () => HireDeveloperScreen(
                      developer: widget.developer,
                      ratingStats: _ratingStats,
                    ),
                  );

                  // Show success message if request was submitted
                  if (result == true && mounted) {
                    // Use postFrameCallback to ensure overlay is ready
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        SnackbarUtil.showSuccess(
                          title: 'Request Submitted!',
                          message:
                              'Your hiring request has been sent to ${widget.developer.name}',
                        );
                      }
                    });
                  }
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: secondaryColor,
            foregroundColor: textColor,
            disabledBackgroundColor: disabledColor,
            disabledForegroundColor: disabledForegroundColor,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              HugeIcon(
                icon: widget.developer.isAvailable
                    ? HugeIcons.strokeRoundedUserAdd02
                    : HugeIcons.strokeRoundedUnavailable,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                widget.developer.isAvailable
                    ? 'Hire ${widget.developer.name.split(' ')[0]}'
                    : 'Currently Unavailable',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSocialLinks() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        children: [
          if (widget.developer.githubUrl != null)
            Expanded(
              child: _buildSocialButton(
                iconData: LucideIcons.github,
                label: 'GitHub',
                url: widget.developer.githubUrl!,
                color: textWhiteColor,
              ),
            ),
          if (widget.developer.githubUrl != null &&
              widget.developer.linkedinUrl != null)
            const SizedBox(width: 12),
          if (widget.developer.linkedinUrl != null)
            Expanded(
              child: _buildSocialButton(
                iconData: LucideIcons.linkedin,
                label: 'LinkedIn',
                url: widget.developer.linkedinUrl!,
                color: linkedInColor,
              ),
            ),
          if (widget.developer.linkedinUrl != null &&
              widget.developer.portfolioUrl != null)
            const SizedBox(width: 12),
          if (widget.developer.portfolioUrl != null)
            Expanded(
              child: _buildSocialButton(
                iconData: LucideIcons.link,
                label: 'Portfolio',
                url: widget.developer.portfolioUrl!,
                color: portfolioColor,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSocialButton({
    required IconData iconData,
    required String label,
    required String url,
    required Color color,
  }) {
    return InkWell(
      onTap: () {
        // TODO: Launch URL using url_launcher package
        // For now, just print the URL
        debugPrint('Opening: $url');
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3), width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(iconData, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
