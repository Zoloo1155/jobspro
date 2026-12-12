import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../repositories/auth_repository.dart';
import '../repositories/chat_repository.dart';
import '../repositories/jobs_repository.dart';
import 'router.dart';

/// Listens to realtime changes while signed in:
///  - new message -> unread badge + small banner (unless that chat is open)
///  - message read -> refresh "seen"
///  - new notification -> bell badge
class InboxListener extends ConsumerStatefulWidget {
  final Widget child;
  const InboxListener({super.key, required this.child});
  @override
  ConsumerState<InboxListener> createState() => _InboxListenerState();
}

class _InboxListenerState extends ConsumerState<InboxListener> {
  RealtimeChannel? _channel;
  StreamSubscription<AuthState>? _authSub;
  String? _uid;

  SupabaseClient get _db => Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _authSub = _db.auth.onAuthStateChange.listen((_) => _sync());
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  void _refreshChats() {
    if (!mounted) return;
    ref.invalidate(conversationsProvider);
  }

  void _sync() {
    if (!mounted) return;
    final uid = _db.auth.currentUser?.id;
    if (uid == _uid) return;
    final old = _channel;
    _channel = null;
    if (old != null) _db.removeChannel(old);
    _uid = uid;
    _refreshChats();
    ref.invalidate(notificationsProvider);
    if (uid == null) return;

    _channel = _db
        .channel('inbox-$uid')
        .onPostgresChanges(event: PostgresChangeEvent.insert, schema: 'public', table: 'messages', callback: _onMessage)
        .onPostgresChanges(event: PostgresChangeEvent.update, schema: 'public', table: 'messages', callback: (_) => _refreshChats())
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'user_id', value: uid),
          callback: (_) {
            if (mounted) ref.invalidate(notificationsProvider);
          },
        )
        .subscribe();
  }

  Future<void> _onMessage(PostgresChangePayload payload) async {
    if (!mounted) return;
    final m = payload.newRecord;
    final convId = m['conversation_id'] as String;
    final known = ref.read(conversationsProvider).valueOrNull;
    final muted = known?.any((c) => c.id == convId && c.muted) ?? false;
    _refreshChats();
    if (m['sender_id'] == _db.auth.currentUser?.id) return;
    if (ActiveChat.id == convId || muted) return; // already looking at it / muted

    final senderId = m['sender_id'] as String;
    final sender = await ref.read(authRepoProvider).fetchProfile(senderId);
    if (!mounted) return;
    final name = sender?.fullName ?? 'Шинэ зурвас';
    final body = (m['body'] ?? '').toString();
    final text = body.isNotEmpty ? body : 'Хавсралт илгээлээ';

    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 4),
      content: Row(children: [
        CircleAvatar(
          radius: 16,
          backgroundImage: sender?.avatarUrl != null ? NetworkImage(sender!.avatarUrl!) : null,
          child: sender?.avatarUrl == null ? const Icon(Icons.person, size: 16) : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
      ]),
      action: SnackBarAction(
        label: 'Нээх',
        onPressed: () => ref.read(routerProvider).push('/chat/$convId', extra: ChatArgs(title: name, avatar: sender?.avatarUrl, otherId: senderId)),
      ),
    ));
  }

  @override
  void dispose() {
    _authSub?.cancel();
    final c = _channel;
    if (c != null) _db.removeChannel(c);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
