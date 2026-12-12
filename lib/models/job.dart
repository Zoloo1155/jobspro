import '../core/labels.dart';
import '../core/money.dart';

class Job {
  final String id;
  final String recruiterId;
  final String title;
  final String company;
  final String jobType;
  final String? location;
  final String? workMode;
  final String? category;

  /// "Бусад" ангилал сонгосон үед ажил олгогчийн өөрөө бичсэн ангилал.
  final String? categoryOther;
  final int? salaryFrom;
  final int? salaryTo;
  final String? description;
  final List<String> tags;
  final String? shift;
  final int positions;
  final DateTime? deadline;
  final String status;
  final DateTime createdAt;
  final bool saved;
  final int applicationCount;
  final double? lat;
  final double? lng;
  final String? address;

  const Job({
    required this.id,
    required this.recruiterId,
    required this.title,
    required this.company,
    required this.jobType,
    this.location,
    this.workMode,
    this.category,
    this.categoryOther,
    this.salaryFrom,
    this.salaryTo,
    this.description,
    this.tags = const [],
    this.shift,
    this.positions = 1,
    this.deadline,
    this.status = 'active',
    required this.createdAt,
    this.saved = false,
    this.applicationCount = 0,
    this.lat,
    this.lng,
    this.address,
  });

  /// Full amounts, never abbreviated: "10,000₮ - 20,000₮".
  String get salaryText {
    if (salaryFrom != null && salaryTo != null) return '${formatMoney(salaryFrom!)} - ${formatMoney(salaryTo!)}';
    if (salaryFrom != null) return formatMoney(salaryFrom!);
    if (salaryTo != null) return formatMoney(salaryTo!);
    return '-';
  }

  /// Харуулах ангилал: "Бусад" бол ажил олгогчийн бичсэн текст, үгүй бол Монгол нэр.
  String get categoryText {
    if (category == L.otherCategoryKey && (categoryOther?.trim().isNotEmpty ?? false)) return categoryOther!.trim();
    return L.category(category);
  }

  bool get hasLocation => lat != null && lng != null;

  /// Address if the recruiter typed one, otherwise the work mode label (Зайнаас / Газар дээр / Холимог).
  String get placeText => (address?.isNotEmpty == true) ? address! : L.workMode(workMode);

  Job copyWith({bool? saved}) => Job(
        id: id, recruiterId: recruiterId, title: title, company: company, jobType: jobType,
        location: location, workMode: workMode, category: category, categoryOther: categoryOther, salaryFrom: salaryFrom,
        salaryTo: salaryTo, description: description, tags: tags, shift: shift, positions: positions,
        deadline: deadline, status: status, createdAt: createdAt, saved: saved ?? this.saved,
        applicationCount: applicationCount, lat: lat, lng: lng, address: address,
      );

  factory Job.fromMap(Map<String, dynamic> m, {Set<String> savedIds = const {}}) {
    int count = 0;
    final apps = m['applications'];
    if (apps is List && apps.isNotEmpty && apps.first is Map) count = (apps.first['count'] ?? 0) as int;
    return Job(
      id: m['id'],
      recruiterId: m['recruiter_id'],
      title: m['title'],
      company: m['company'],
      jobType: m['job_type'] ?? 'Part-Time',
      location: m['location'],
      workMode: m['work_mode'],
      category: m['category'],
      categoryOther: m['category_other'],
      salaryFrom: (m['salary_from'] as num?)?.toInt(),
      salaryTo: (m['salary_to'] as num?)?.toInt(),
      description: m['description'],
      tags: List<String>.from(m['tags'] ?? const []),
      shift: m['shift'],
      positions: m['positions'] ?? 1,
      deadline: m['deadline'] != null ? DateTime.parse(m['deadline']) : null,
      status: m['status'] ?? 'active',
      createdAt: DateTime.parse(m['created_at']),
      saved: savedIds.contains(m['id']),
      applicationCount: count,
      lat: (m['lat'] as num?)?.toDouble(),
      lng: (m['lng'] as num?)?.toDouble(),
      address: m['address'],
    );
  }
}

class Applicant {
  final String applicationId;
  final String jobId;
  final String status;
  final int matchPercent;
  final String? description;
  final Map<String, dynamic> answers;
  final Map<String, dynamic> profile;
  Applicant({
    required this.applicationId,
    required this.jobId,
    required this.status,
    required this.matchPercent,
    required this.description,
    required this.answers,
    required this.profile,
  });

  String get name => profile['full_name'] ?? 'Нэргүй';
  String? get avatar => profile['avatar_url'];
  double get rating => (profile['avg_rating'] ?? 0).toDouble();
  int get totalJobs => profile['total_jobs'] ?? 0;
  String get role => profile['role'] ?? 'Student';
  String? get university => profile['university'];
  String? get phone => profile['phone'];
  List<String> get skills => List<String>.from(profile['skills'] ?? const []);
  String get profileId => profile['id'];
  bool get isMatched => status == 'matched';

  factory Applicant.fromMap(Map<String, dynamic> m) => Applicant(
        applicationId: m['id'],
        jobId: m['job_id'],
        status: m['status'],
        matchPercent: m['match_percent'] ?? 0,
        description: m['description'],
        answers: Map<String, dynamic>.from(m['answers'] ?? {}),
        profile: Map<String, dynamic>.from(m['profiles'] ?? {}),
      );
}

String timeAgo(DateTime t) {
  final d = DateTime.now().difference(t.toLocal());
  if (d.inMinutes < 1) return 'дөнгөж сая';
  if (d.inMinutes < 60) return '${d.inMinutes} минутын өмнө';
  if (d.inHours < 24) return '${d.inHours} цагийн өмнө';
  if (d.inDays < 7) return '${d.inDays} өдрийн өмнө';
  return '${(d.inDays / 7).floor()} долоо хоногийн өмнө';
}
