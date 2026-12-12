class Conversation {
  final String id;
  final String myId;
  final String otherId;
  final String otherName;
  final String? otherAvatar;
  final String lastMessage;
  final DateTime? lastMessageAt;
  final String? lastSenderId;

  /// Надад ирсэн, уншаагүй зурвасын тоо.
  final int unread;

  /// Нөгөө хүн чатыг хамгийн сүүлд нээж уншсан цаг.
  final DateTime? otherLastRead;
  final bool favorite;
  final bool muted;
  final bool archived;

  const Conversation({
    required this.id,
    required this.myId,
    required this.otherId,
    required this.otherName,
    this.otherAvatar,
    required this.lastMessage,
    this.lastMessageAt,
    this.lastSenderId,
    this.unread = 0,
    this.otherLastRead,
    this.favorite = false,
    this.muted = false,
    this.archived = false,
  });

  bool get lastFromMe => lastSenderId == myId;

  /// Миний сүүлийн зурвасыг нөгөө хүн харсан эсэх.
  bool get seenByOther =>
      lastFromMe && otherLastRead != null && lastMessageAt != null && !otherLastRead!.isBefore(lastMessageAt!);

  bool get hasMessages => lastMessage.isNotEmpty;

  factory Conversation.fromMap(Map<String, dynamic> m, String myId) {
    final iAmA = m['user_a'] == myId;
    final other = (iAmA ? m['b'] : m['a']) as Map? ?? const {};
    List<String> list(String k) => List<String>.from(m[k] ?? const []);
    DateTime? ts(dynamic v) => v == null ? null : DateTime.parse(v as String).toLocal();
    final name = (other['full_name'] as String?)?.trim() ?? '';
    return Conversation(
      id: m['id'] as String,
      myId: myId,
      otherId: (iAmA ? m['user_b'] : m['user_a']) as String,
      otherName: name.isEmpty ? 'Хэрэглэгч' : name,
      otherAvatar: other['avatar_url'] as String?,
      lastMessage: (m['last_message'] ?? '') as String,
      lastMessageAt: ts(m['last_message_at']),
      lastSenderId: m['last_sender_id'] as String?,
      unread: ((iAmA ? m['unread_a'] : m['unread_b']) ?? 0) as int,
      otherLastRead: ts(iAmA ? m['last_read_b'] : m['last_read_a']),
      favorite: list('favorite_by').contains(myId),
      muted: list('muted_by').contains(myId),
      archived: list('archived_by').contains(myId),
    );
  }
}

/// Өнөөдөр бол цаг (14:05), өмнөх өдрүүд бол "10-р сарын 7".
String shortTime(DateTime t) {
  final now = DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  if (t.year == now.year && t.month == now.month && t.day == now.day) return '${two(t.hour)}:${two(t.minute)}';
  return '${t.month}-р сарын ${t.day}';
}
