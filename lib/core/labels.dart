import 'package:flutter/material.dart';

/// Өгөгдлийн санд тогтвортой англи түлхүүрээр хадгалагддаг утгуудын Монгол нэршил.
/// Танигдаагүй утга ирвэл түлхүүрийг нь шууд харуулна.
class L {
  static const jobTypes = {
    'Full-time': 'Бүтэн цагийн',
    'Part-Time': 'Хагас цагийн',
    'Contract': 'Гэрээт',
    'Freelance': 'Чөлөөт (Freelance)',
  };

  static const workModes = {
    'Remote': 'Зайнаас',
    'On-site': 'Газар дээр',
    'Hybrid': 'Хосолсон',
  };

  static const roles = {
    'Student': 'Оюутан',
    'Freelancer': 'Чөлөөт ажилтан',
    'Professional': 'Мэргэжилтэн',
  };

  static const genders = {
    'Male': 'Эрэгтэй',
    'Female': 'Эмэгтэй',
    'Other': 'Бусад',
  };

  static const categories = {
    'Surveys & Research': 'Судалгаа, санал асуулга',
    'IT & Tech Services': 'IT, технологи',
    'Marketing & Social Media': 'Маркетинг, сошиал медиа',
    'Gig-Based Jobs': 'Түр ажил',
    'Event Staff': 'Арга хэмжээний ажилтан',
    'Creative & Design': 'Бүтээлч, дизайн',
    'Delivery': 'Хүргэлт',
    'Other': 'Бусад',
  };

  static const applicationStatus = {
    'applied': 'Илгээсэн',
    'shortlisted': 'Сонгогдсон',
    'interview': 'Ярилцлага',
    'matched': 'Match болсон',
    'accepted': 'Баталгаажсан',
    'rejected': 'Татгалзсан',
  };

  static const jobStatus = {
    'active': 'Идэвхтэй',
    'filled': 'Дүүрсэн',
    'closed': 'Хаагдсан',
    'draft': 'Ноорог',
  };

  static const otherCategoryKey = 'Other';
  static const studentRoleKey = 'Student';

  static String _get(Map<String, String> m, String? k) => k == null ? '' : (m[k] ?? k);

  static String jobType(String? k) => _get(jobTypes, k);
  static String workMode(String? k) => _get(workModes, k);
  static String role(String? k) => _get(roles, k);
  static String gender(String? k) => _get(genders, k);
  static String category(String? k) => _get(categories, k);
  static String appStatus(String? k) => _get(applicationStatus, k);
  static String jobState(String? k) => _get(jobStatus, k);
  static String status(String? k) => appStatus(k);

  /// Dropdown-д зориулсан: утга нь англи түлхүүр, харагдах нь Монгол.
  static List<DropdownMenuItem<String>> items(Map<String, String> m) => [
        for (final e in m.entries)
          DropdownMenuItem<String>(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis)),
      ];
}
