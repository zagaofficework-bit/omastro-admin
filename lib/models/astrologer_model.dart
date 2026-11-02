class AstrologerModel {
  final String id;
  final String email;
  final String name;
  final String firebaseUid;
  final String bio;
  final int experienceYears;
  final List<String> languages;
  final List<String> skills;
  final List<String> categories;
  final double chatRate;
  final double callRate;
  final double videoRate;
  final double pricePerMinute;
  final double rating;
  final int reviewsCount;
  final int totalMinutesConsulted;
  final bool isOnline;
  final String? avatarUrl;
  final DateTime createdAt;
  final String? initialPassword; // Stored temporarily when created by admin for sharing

  AstrologerModel({
    required this.id,
    required this.email,
    required this.name,
    required this.firebaseUid,
    this.bio = '',
    this.experienceYears = 0,
    this.languages = const [],
    this.skills = const [],
    this.categories = const [],
    this.chatRate = 0.0,
    this.callRate = 0.0,
    this.videoRate = 0.0,
    this.pricePerMinute = 0.0,
    this.rating = 5.0,
    this.reviewsCount = 0,
    this.totalMinutesConsulted = 0,
    this.isOnline = false,
    this.avatarUrl,
    DateTime? createdAt,
    this.initialPassword,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Zero-state rule: If bio is empty and all rates are 0, astrologer must complete onboarding in mobile app
  bool get isPendingOnboarding {
    return bio.trim().isEmpty && chatRate <= 0 && callRate <= 0 && videoRate <= 0;
  }

  String get displayName => name.isNotEmpty ? name : email.split('@').first;

  String get initials {
    final parts = displayName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'AS';
  }

  AstrologerModel copyWith({
    String? id,
    String? email,
    String? name,
    String? firebaseUid,
    String? bio,
    int? experienceYears,
    List<String>? languages,
    List<String>? skills,
    List<String>? categories,
    double? chatRate,
    double? callRate,
    double? videoRate,
    double? pricePerMinute,
    double? rating,
    int? reviewsCount,
    int? totalMinutesConsulted,
    bool? isOnline,
    String? avatarUrl,
    DateTime? createdAt,
    String? initialPassword,
  }) {
    return AstrologerModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      firebaseUid: firebaseUid ?? this.firebaseUid,
      bio: bio ?? this.bio,
      experienceYears: experienceYears ?? this.experienceYears,
      languages: languages ?? this.languages,
      skills: skills ?? this.skills,
      categories: categories ?? this.categories,
      chatRate: chatRate ?? this.chatRate,
      callRate: callRate ?? this.callRate,
      videoRate: videoRate ?? this.videoRate,
      pricePerMinute: pricePerMinute ?? this.pricePerMinute,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      totalMinutesConsulted: totalMinutesConsulted ?? this.totalMinutesConsulted,
      isOnline: isOnline ?? this.isOnline,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      initialPassword: initialPassword ?? this.initialPassword,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'firebase_uid': firebaseUid,
      'bio': bio,
      'experience_years': experienceYears,
      'languages': languages,
      'skills': skills,
      'categories': categories,
      'chat_rate': chatRate,
      'call_rate': callRate,
      'video_rate': videoRate,
      'price_per_minute': pricePerMinute,
      'rating': rating,
      'reviews_count': reviewsCount,
      'total_minutes_consulted': totalMinutesConsulted,
      'is_online': isOnline,
      'avatar_url': avatarUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory AstrologerModel.fromJson(Map<String, dynamic> json) {
    final profilesMap = json['profiles'] is Map ? json['profiles'] as Map<String, dynamic> : null;
    final extractedEmail = json['email']?.toString() ?? profilesMap?['email']?.toString() ?? '';

    return AstrologerModel(
      id: json['id']?.toString() ?? '',
      email: extractedEmail,
      name: json['name']?.toString() ?? '',
      firebaseUid: json['firebase_uid']?.toString() ?? '',
      bio: json['bio']?.toString() ?? '',
      experienceYears: (json['experience_years'] as num?)?.toInt() ?? 0,
      languages: (json['languages'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      skills: (json['skills'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      categories: (json['categories'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      chatRate: (json['chat_rate'] as num?)?.toDouble() ?? 0.0,
      callRate: (json['call_rate'] as num?)?.toDouble() ?? 0.0,
      videoRate: (json['video_rate'] as num?)?.toDouble() ?? 0.0,
      pricePerMinute: (json['price_per_minute'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      reviewsCount: (json['reviews_count'] as num?)?.toInt() ?? 0,
      totalMinutesConsulted: (json['total_minutes_consulted'] as num?)?.toInt() ?? 0,
      isOnline: json['is_online'] == true,
      avatarUrl: json['avatar_url']?.toString(),
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
    );
  }
}
