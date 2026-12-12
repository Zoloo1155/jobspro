import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/job.dart';
import 'auth_repository.dart';

class JobFilter {
  final String query;
  final String? category;
  final String? jobType;
  final int? minSalary;
  const JobFilter({this.query = '', this.category, this.jobType, this.minSalary});

  JobFilter copyWith({String? query, String? category, String? jobType, int? minSalary, bool clearCategory = false, bool clearType = false}) =>
      JobFilter(
        query: query ?? this.query,
        category: clearCategory ? null : (category ?? this.category),
        jobType: clearType ? null : (jobType ?? this.jobType),
        minSalary: minSalary ?? this.minSalary,
      );
}

class JobsRepository {
  final SupabaseClient _db;
  JobsRepository(this._db);
  String get _uid => _db.auth.currentUser!.id;

  Future<Set<String>> _savedIds() async {
    final rows = await _db.from('saved_jobs').select('job_id').eq('user_id', _uid);
    return rows.map<String>((r) => r['job_id'] as String).toSet();
  }

  // ── Job seeker side ──
  Future<List<Job>> searchJobs(JobFilter f) async {
    var q = _db.from('jobs').select().eq('status', 'active');
    // Search by job name, organization name or category. Characters that break the filter syntax are removed.
    final text = f.query.replaceAll(RegExp(r'[,()%*\\]'), ' ').trim();
    if (text.isNotEmpty) q = q.or('title.ilike.%$text%,company.ilike.%$text%,category.ilike.%$text%,category_other.ilike.%$text%');
    if (f.category != null) q = q.eq('category', f.category!);
    if (f.jobType != null) q = q.eq('job_type', f.jobType!);
    if (f.minSalary != null) q = q.gte('salary_to', f.minSalary!);
    final rows = await q.order('created_at', ascending: false).limit(50);
    final saved = await _savedIds();
    return rows.map<Job>((m) => Job.fromMap(m, savedIds: saved)).toList();
  }

  Future<Job> getJob(String id) async {
    final row = await _db.from('jobs').select().eq('id', id).single();
    final saved = await _savedIds();
    return Job.fromMap(row, savedIds: saved);
  }

  Future<List<Map<String, dynamic>>> jobQuestions(String jobId) async =>
      List<Map<String, dynamic>>.from(await _db.from('job_questions').select().eq('job_id', jobId));

  Future<void> toggleSave(String jobId, bool save) async {
    if (save) {
      await _db.from('saved_jobs').upsert({'user_id': _uid, 'job_id': jobId});
    } else {
      await _db.from('saved_jobs').delete().eq('user_id', _uid).eq('job_id', jobId);
    }
  }

  Future<void> apply(String jobId, Map<String, dynamic> answers, String description) async {
    await _db.from('applications').insert({
      'job_id': jobId,
      'applicant_id': _uid,
      'answers': answers,
      'description': description,
    });
  }

  Future<List<Map<String, dynamic>>> myApplications() async => List<Map<String, dynamic>>.from(
      await _db.from('applications').select('*, jobs(id, title, company, recruiter_id)').eq('applicant_id', _uid).order('created_at', ascending: false));

  // ── Recruiter side ──
  Future<List<Job>> myJobs({String? status}) async {
    var q = _db.from('jobs').select('*, applications(count)').eq('recruiter_id', _uid);
    if (status != null) q = q.eq('status', status);
    final rows = await q.order('created_at', ascending: false);
    return rows.map<Job>((m) => Job.fromMap(m)).toList();
  }

  Future<Map<String, num>> recruiterStats() async {
    final jobs = await myJobs();
    final profile = await _db.from('profiles').select('avg_rating').eq('id', _uid).single();
    final active = jobs.where((j) => j.status == 'active').toList();
    return {
      'active': active.length,
      'total': jobs.length,
      'rating': (profile['avg_rating'] ?? 0) as num,
      'vacancy': active.fold<int>(0, (s, j) => s + j.positions),
    };
  }

  Future<String> createJob(Map<String, dynamic> values, List<Map<String, dynamic>> questions) async {
    final row = await _db.from('jobs').insert({...values, 'recruiter_id': _uid}).select('id').single();
    final id = row['id'] as String;
    if (questions.isNotEmpty) {
      await _db.from('job_questions').insert(questions.map((q) => {...q, 'job_id': id}).toList());
    }
    return id;
  }

  Future<void> setJobStatus(String id, String status) => _db.from('jobs').update({'status': status}).eq('id', id);

  Future<void> deleteJob(String id) => _db.from('jobs').delete().eq('id', id);

  Future<List<Applicant>> applicants(String jobId) async {
    final rows = await _db.from('applications').select('*, profiles(*)').eq('job_id', jobId).order('created_at');
    return rows.map<Applicant>((m) => Applicant.fromMap(m)).toList();
  }

  Future<void> setApplicationStatus(String applicationId, String status) =>
      _db.from('applications').update({'status': status}).eq('id', applicationId);

  Future<List<Map<String, dynamic>>> reviewsFor(String userId) async => List<Map<String, dynamic>>.from(
      await _db.from('reviews').select('*, reviewer:profiles!reviews_reviewer_id_fkey(full_name, avatar_url)').eq('reviewee_id', userId).order('created_at', ascending: false));

  /// Rating + review between matched people (recruiter <-> applicant). One per person per job.
  Future<void> addReview({required String jobId, required String revieweeId, required int rating, String? comment}) async {
    await _db.from('reviews').insert({
      'job_id': jobId,
      'reviewer_id': _uid,
      'reviewee_id': revieweeId,
      'rating': rating,
      'comment': comment,
    });
  }

  // ── Notifications ──
  Future<List<Map<String, dynamic>>> notifications() async => List<Map<String, dynamic>>.from(
      await _db.from('notifications').select().eq('user_id', _uid).order('created_at', ascending: false).limit(50));

  Future<void> markNotificationRead(String id) => _db.from('notifications').update({'read': true}).eq('id', id);

  Future<Map<String, dynamic>> notificationSettings() async {
    final row = await _db.from('notification_settings').select().eq('user_id', _uid).maybeSingle();
    if (row != null) return row;
    await _db.from('notification_settings').insert({'user_id': _uid});
    return await _db.from('notification_settings').select().eq('user_id', _uid).single();
  }

  Future<void> updateNotificationSetting(String key, bool value) =>
      _db.from('notification_settings').update({key: value}).eq('user_id', _uid);

  Future<List<Map<String, dynamic>>> faqs() async => List<Map<String, dynamic>>.from(await _db.from('faqs').select().order('id'));
}

final jobsRepoProvider = Provider((ref) => JobsRepository(ref.watch(supabaseProvider)));

final jobFilterProvider = StateProvider<JobFilter>((ref) => const JobFilter());

final suggestedJobsProvider = FutureProvider.autoDispose<List<Job>>((ref) => ref.watch(jobsRepoProvider).searchJobs(const JobFilter()));
final searchResultsProvider = FutureProvider.autoDispose<List<Job>>((ref) => ref.watch(jobsRepoProvider).searchJobs(ref.watch(jobFilterProvider)));
final jobProvider = FutureProvider.autoDispose.family<Job, String>((ref, id) => ref.watch(jobsRepoProvider).getJob(id));
final myJobsProvider = FutureProvider.autoDispose.family<List<Job>, String?>((ref, status) => ref.watch(jobsRepoProvider).myJobs(status: status));
final recruiterStatsProvider = FutureProvider.autoDispose<Map<String, num>>((ref) => ref.watch(jobsRepoProvider).recruiterStats());
final applicantsProvider = FutureProvider.autoDispose.family<List<Applicant>, String>((ref, jobId) => ref.watch(jobsRepoProvider).applicants(jobId));
final notificationsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) => ref.watch(jobsRepoProvider).notifications());
