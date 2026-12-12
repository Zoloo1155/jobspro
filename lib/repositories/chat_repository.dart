import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import '../core/errors.dart';
import '../core/widgets/inputs.dart';
import '../models/conversation.dart';
import 'auth_repository.dart';

class ChatRepository {
  final SupabaseClient _db;
  ChatRepository(this._db);
  String get uid => _db.auth.currentUser!.id;

  static const _select =
      '*, a:profiles!conversations_user_a_fkey(id, full_name, avatar_url), b:profiles!conversations_user_b_fkey(id, full_name, avatar_url)';

  Future<List<Conversation>> conversations() async {
    final rows = await _db.from('conversations').select(_select).or('user_a.eq.$uid,user_b.eq.$uid').order('last_message_at', ascending: false);
    return rows.map<Conversation>((r) => Conversation.fromMap(r, uid)).where((c) => c.hasMessages).toList();
  }

  /// Эхлээд жагсаалтыг өгч, дараа нь чат бүрийн өөрчлөлт (шинэ зурвас, уншсан г.м) гарах бүрт дахин өгнө.
  Stream<List<Conversation>> conversationsStream() async* {
    yield await conversations();
    await for (final _ in _db.from('conversations').stream(primaryKey: ['id']).skip(1)) {
      yield await conversations();
    }
  }

  /// [otherId]-тай 1:1 чатыг нээнэ (байхгүй бол үүсгэнэ).
  Future<String> openConversation(String otherId) async {
    final existing = await _db
        .from('conversations')
        .select('id')
        .or('and(user_a.eq.$uid,user_b.eq.$otherId),and(user_a.eq.$otherId,user_b.eq.$uid)')
        .maybeSingle();
    if (existing != null) return existing['id'];
    final row = await _db.from('conversations').insert({'user_a': uid, 'user_b': otherId}).select('id').single();
    return row['id'];
  }

  Stream<List<Map<String, dynamic>>> messages(String conversationId) =>
      _db.from('messages').stream(primaryKey: ['id']).eq('conversation_id', conversationId).order('created_at', ascending: true);

  Stream<Map<String, dynamic>?> conversationRow(String id) =>
      _db.from('conversations').stream(primaryKey: ['id']).eq('id', id).map((rows) => rows.isEmpty ? null : rows.first);

  /// conversation болон уншаагүй тоолуурыг шинэчлэх ажлыг өгөгдлийн сангийн trigger хийнэ.
  Future<void> send(String conversationId, String body) async {
    await _db.from('messages').insert({
      'conversation_id': conversationId,
      'sender_id': uid,
      'body': body,
    });
  }

  /// Чатыг нээхэд: ирсэн зурвасуудыг "уншсан" болгож, нөгөө хүнд "харсан" гэж харагдуулна.
  Future<void> markRead(String conversationId) async {
    await _db.rpc('mark_conversation_read', params: {'p_conv': conversationId});
  }

  Future<void> deleteConversation(String id) => _db.from('conversations').delete().eq('id', id);

  Future<void> toggleFlag(String id, String column, bool on) async {
    final row = await _db.from('conversations').select(column).eq('id', id).single();
    final list = List<String>.from(row[column] ?? const []);
    on ? list.add(uid) : list.remove(uid);
    await _db.from('conversations').update({column: list.toSet().toList()}).eq('id', id);
  }
}

final chatRepoProvider = Provider((ref) => ChatRepository(ref.watch(supabaseProvider)));

final conversationsProvider = StreamProvider.autoDispose<List<Conversation>>((ref) => ref.watch(chatRepoProvider).conversationsStream());

/// Нийт уншаагүй зурвасын тоо (архивлаагүй чатуудаас).
final unreadChatCountProvider = Provider.autoDispose<int>((ref) {
  final list = ref.watch(conversationsProvider).valueOrNull ?? const <Conversation>[];
  return list.where((c) => !c.archived).fold<int>(0, (sum, c) => sum + c.unread);
});

final messagesProvider = StreamProvider.autoDispose.family<List<Map<String, dynamic>>, String>((ref, id) => ref.watch(chatRepoProvider).messages(id));

final conversationRowProvider = StreamProvider.autoDispose.family<Map<String, dynamic>?, String>((ref, id) => ref.watch(chatRepoProvider).conversationRow(id));

class ChatArgs {
  final String title;
  final String? avatar;
  final String otherId;
  const ChatArgs({required this.title, this.avatar, required this.otherId});
}

/// Одоо нээлттэй байгаа чатын id (тэр чатын шинэ зурвасад товч мэдэгдэл гаргахгүй).
class ActiveChat {
  static String? id;
}

/// [otherId]-тай чатыг нээж (байхгүй бол үүсгэж) чатын дэлгэц рүү шилжинэ.
Future<void> openChatWith(BuildContext context, WidgetRef ref, {required String otherId, String? fallbackTitle}) async {
  try {
    final repo = ref.read(chatRepoProvider);
    final id = await repo.openConversation(otherId);
    final profile = await ref.read(authRepoProvider).fetchProfile(otherId);
    if (!context.mounted) return;
    await context.push('/chat/$id',
        extra: ChatArgs(title: profile?.fullName ?? fallbackTitle ?? 'Чат', avatar: profile?.avatarUrl, otherId: otherId));
    if (context.mounted) ref.invalidate(conversationsProvider);
  } catch (e) {
    if (context.mounted) showSnack(context, errorText(e), error: true);
  }
}
