class DeveloperModel {
  final String id;
  final String name;
  final String title;
  final String avatarAssetPath;
  final List<String> skills;
  final bool isAvailable;
  final String? githubUrl;
  final String? linkedinUrl;
  final String? portfolioUrl;

  DeveloperModel({
    required this.id,
    required this.name,
    required this.title,
    required this.avatarAssetPath,
    required this.skills,
    this.isAvailable = true,
    this.githubUrl,
    this.linkedinUrl,
    this.portfolioUrl,
  });

  // Factory constructor for error handling
  factory DeveloperModel.fromJson(Map<String, dynamic> json) {
    try {
      return DeveloperModel(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? 'Unknown Developer',
        title: json['title']?.toString() ?? 'Developer',
        avatarAssetPath: json['avatar_url']?.toString() ?? '',
        skills:
            (json['skills'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        isAvailable: json['is_available'] as bool? ?? true,
        githubUrl: json['github_url']?.toString(),
        linkedinUrl: json['linkedin_url']?.toString(),
        portfolioUrl: json['portfolio_url']?.toString(),
      );
    } catch (e) {
      throw FormatException('Failed to parse DeveloperModel: $e');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'title': title,
      'avatar_url': avatarAssetPath,
      'skills': skills,
      'is_available': isAvailable,
      if (githubUrl != null) 'github_url': githubUrl,
      if (linkedinUrl != null) 'linkedin_url': linkedinUrl,
      if (portfolioUrl != null) 'portfolio_url': portfolioUrl,
    };
  }
}
