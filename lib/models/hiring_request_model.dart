class HiringRequestModel {
  final String id;
  final String clientId;
  final String developerId;
  final String projectTitle;
  final String projectDescription;
  final String budget;
  final DateTime startDate;
  final String duration;
  final String contactEmail;
  final String? contactPhone;
  final String? message;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  HiringRequestModel({
    required this.id,
    required this.clientId,
    required this.developerId,
    required this.projectTitle,
    required this.projectDescription,
    required this.budget,
    required this.startDate,
    required this.duration,
    required this.contactEmail,
    this.contactPhone,
    this.message,
    this.status = 'pending',
    required this.createdAt,
    required this.updatedAt,
  });

  /// Factory constructor for creating model from JSON
  factory HiringRequestModel.fromJson(Map<String, dynamic> json) {
    try {
      return HiringRequestModel(
        id: json['id']?.toString() ?? '',
        clientId: json['client_id']?.toString() ?? '',
        developerId: json['developer_id']?.toString() ?? '',
        projectTitle: json['project_title']?.toString() ?? '',
        projectDescription: json['project_description']?.toString() ?? '',
        budget: json['budget']?.toString() ?? '',
        startDate: json['start_date'] != null
            ? DateTime.parse(json['start_date'].toString())
            : DateTime.now(),
        duration: json['duration']?.toString() ?? '',
        contactEmail: json['contact_email']?.toString() ?? '',
        contactPhone: json['contact_phone']?.toString(),
        message: json['message']?.toString(),
        status: json['status']?.toString() ?? 'pending',
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'].toString())
            : DateTime.now(),
        updatedAt: json['updated_at'] != null
            ? DateTime.parse(json['updated_at'].toString())
            : DateTime.now(),
      );
    } catch (e) {
      throw FormatException('Failed to parse HiringRequestModel: $e');
    }
  }

  /// Convert model to JSON for database operations
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      'developer_id': developerId,
      'project_title': projectTitle,
      'project_description': projectDescription,
      'budget': budget,
      'start_date': startDate.toIso8601String().split('T')[0], // Date only
      'duration': duration,
      'contact_email': contactEmail,
      if (contactPhone != null) 'contact_phone': contactPhone,
      if (message != null) 'message': message,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Create JSON for insert operation (without id and timestamps)
  Map<String, dynamic> toInsertJson() {
    return {
      'client_id': clientId,
      'developer_id': developerId,
      'project_title': projectTitle,
      'project_description': projectDescription,
      'budget': budget,
      'start_date': startDate.toIso8601String().split('T')[0],
      'duration': duration,
      'contact_email': contactEmail,
      if (contactPhone != null && contactPhone!.isNotEmpty)
        'contact_phone': contactPhone,
      if (message != null && message!.isNotEmpty) 'message': message,
      'status': status,
    };
  }

  /// Validation helpers
  static String? validateProjectTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Project title is required';
    }
    if (value.trim().length < 5) {
      return 'Project title must be at least 5 characters';
    }
    if (value.trim().length > 100) {
      return 'Project title cannot exceed 100 characters';
    }
    return null;
  }

  static String? validateProjectDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Project description is required';
    }
    if (value.trim().length < 20) {
      return 'Description must be at least 20 characters';
    }
    if (value.trim().length > 500) {
      return 'Description cannot exceed 500 characters';
    }
    return null;
  }

  static String? validateBudget(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Budget is required';
    }
    // Remove currency symbols and commas
    final cleanValue = value.replaceAll(RegExp(r'[^\d.]'), '');
    if (cleanValue.isEmpty) {
      return 'Please enter a valid budget amount';
    }
    final number = double.tryParse(cleanValue);
    if (number == null || number <= 0) {
      return 'Budget must be a positive number';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    // Basic email regex
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    // Phone is optional, so null/empty is valid
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    // Remove common formatting characters
    final cleanValue = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    // Check if it contains only digits and optional + at start
    if (!RegExp(r'^\+?\d{10,15}$').hasMatch(cleanValue)) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  static String? validateStartDate(DateTime? value) {
    if (value == null) {
      return 'Start date is required';
    }
    // Check if date is in the past (before today)
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final selectedDate = DateTime(value.year, value.month, value.day);

    if (selectedDate.isBefore(todayDate)) {
      return 'Start date cannot be in the past';
    }
    return null;
  }

  static String? validateDuration(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please select a project duration';
    }
    return null;
  }

  /// Copy with method for updating fields
  HiringRequestModel copyWith({
    String? id,
    String? clientId,
    String? developerId,
    String? projectTitle,
    String? projectDescription,
    String? budget,
    DateTime? startDate,
    String? duration,
    String? contactEmail,
    String? contactPhone,
    String? message,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HiringRequestModel(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      developerId: developerId ?? this.developerId,
      projectTitle: projectTitle ?? this.projectTitle,
      projectDescription: projectDescription ?? this.projectDescription,
      budget: budget ?? this.budget,
      startDate: startDate ?? this.startDate,
      duration: duration ?? this.duration,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      message: message ?? this.message,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
