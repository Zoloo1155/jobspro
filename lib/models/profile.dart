class Profile {
  final String id;
  final String? fullName;
  final String? email;
  final String? phone;
  final String? gender;
  final String? role;
  final String userType; // seeker | recruiter
  final String? avatarUrl;
  final String? location;
  final String? university;
  final String language;
  final List<String> skills;
  final List<String> workPreferences;
  final double avgRating;
  final int hireRate;
  final int totalJobs;
  final bool onboarded;

  const Profile({
    required this.id,
    this.fullName,
    this.email,
    this.phone,
    this.gender,
    this.role,
    this.userType = 'seeker',
    this.avatarUrl,
    this.location,
    this.university,
    this.language = 'English',
    this.skills = const [],
    this.workPreferences = const [],
    this.avgRating = 0,
    this.hireRate = 0,
    this.totalJobs = 0,
    this.onboarded = false,
  });

  bool get isRecruiter => userType == 'recruiter';

  factory Profile.fromMap(Map<String, dynamic> m) => Profile(
        id: m['id'],
        fullName: m['full_name'],
        email: m['email'],
        phone: m['phone'],
        gender: m['gender'],
        role: m['role'],
        userType: m['user_type'] ?? 'seeker',
        avatarUrl: m['avatar_url'],
        location: m['location'],
        university: m['university'],
        language: m['language'] ?? 'English',
        skills: List<String>.from(m['skills'] ?? const []),
        workPreferences: List<String>.from(m['work_preferences'] ?? const []),
        avgRating: (m['avg_rating'] ?? 0).toDouble(),
        hireRate: m['hire_rate'] ?? 0,
        totalJobs: m['total_jobs'] ?? 0,
        onboarded: m['onboarded'] ?? false,
      );
}
