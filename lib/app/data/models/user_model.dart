class UserModel {
  String id;
  String username;
  String email;
  String firstName;
  String lastName;
  String? avatar;
  String role;
  bool isActive;
  UserSubscription subscription;
  UserPreferences preferences;
  UserStats stats;
  DateTime? lastLogin;
  bool emailVerified;
  DateTime createdAt;
  DateTime updatedAt;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.avatar,
    this.role = 'user',
    this.isActive = true,
    required this.subscription,
    required this.preferences,
    required this.stats,
    this.lastLogin,
    this.emailVerified = false,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName';
  String get initials => '${firstName[0]}${lastName[0]}'.toUpperCase();

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? json['id'],
      username: json['username'],
      email: json['email'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      avatar: json['avatar'],
      role: json['role'] ?? 'user',
      isActive: json['isActive'] ?? true,
      subscription: json['subscription'] != null
          ? UserSubscription.fromJson(json['subscription'])
          : UserSubscription(),
      preferences: json['preferences'] != null
          ? UserPreferences.fromJson(json['preferences'])
          : UserPreferences(),
      stats: json['stats'] != null
          ? UserStats.fromJson(json['stats'])
          : UserStats(),
      lastLogin: json['lastLogin'] != null
          ? DateTime.parse(json['lastLogin'])
          : null,
      emailVerified: json['emailVerified'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'avatar': avatar,
      'role': role,
      'isActive': isActive,
      'subscription': subscription.toJson(),
      'preferences': preferences.toJson(),
      'stats': stats.toJson(),
      'lastLogin': lastLogin?.toIso8601String(),
      'emailVerified': emailVerified,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? username,
    String? email,
    String? firstName,
    String? lastName,
    String? avatar,
    String? role,
    bool? isActive,
    UserSubscription? subscription,
    UserPreferences? preferences,
    UserStats? stats,
    DateTime? lastLogin,
    bool? emailVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      avatar: avatar ?? this.avatar,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      subscription: subscription ?? this.subscription,
      preferences: preferences ?? this.preferences,
      stats: stats ?? this.stats,
      lastLogin: lastLogin ?? this.lastLogin,
      emailVerified: emailVerified ?? this.emailVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class UserSubscription {
  String type;
  DateTime? expiresAt;
  List<String> features;

  UserSubscription({
    this.type = 'free',
    this.expiresAt,
    this.features = const [],
  });

  bool get isPremium => type != 'free';
  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);

  factory UserSubscription.fromJson(Map<String, dynamic> json) {
    return UserSubscription(
      type: json['type'] ?? 'free',
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'])
          : null,
      features: List<String>.from(json['features'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'expiresAt': expiresAt?.toIso8601String(),
      'features': features,
    };
  }
}

class UserPreferences {
  String theme;
  String language;
  UserNotifications notifications;

  UserPreferences({
    this.theme = 'dark',
    this.language = 'en',
    UserNotifications? notifications,
  }) : notifications = notifications ?? UserNotifications();

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      theme: json['theme'] ?? 'dark',
      language: json['language'] ?? 'en',
      notifications: json['notifications'] != null
          ? UserNotifications.fromJson(json['notifications'])
          : UserNotifications(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'theme': theme,
      'language': language,
      'notifications': notifications.toJson(),
    };
  }
}

class UserNotifications {
  bool email;
  bool push;

  UserNotifications({
    this.email = true,
    this.push = true,
  });

  factory UserNotifications.fromJson(Map<String, dynamic> json) {
    return UserNotifications(
      email: json['email'] ?? true,
      push: json['push'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'push': push,
    };
  }
}

class UserStats {
  int totalProjects;
  int totalExports;
  int storageUsed;

  UserStats({
    this.totalProjects = 0,
    this.totalExports = 0,
    this.storageUsed = 0,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      totalProjects: json['totalProjects'] ?? 0,
      totalExports: json['totalExports'] ?? 0,
      storageUsed: json['storageUsed'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalProjects': totalProjects,
      'totalExports': totalExports,
      'storageUsed': storageUsed,
    };
  }
}
