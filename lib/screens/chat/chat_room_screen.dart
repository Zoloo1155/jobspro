import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../repositories/chat_repository.dart';

class ChatRoomScreen extends ConsumerStatefulWidget {
  final String conversationId;
  final ChatArgs? args;
  const ChatRoomScreen({super.key, required this.conversationId, this.args});
  @override
  ConsumerState<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends ConsumerState<ChatRoomScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  bool _marking = false;

  String get _title => widget.args?.title ?? 'Чат';
  String? get _avatar => widget.args?.avatar;

  @override
  void initState() {
    super.initState();
    ActiveChat.id = widget.conversationId; // no banner for this chat while it is open
    _markRead();
  }

  @override
  void dispose() {
    if (ActiveChat.id == widget.conversationId) ActiveChat.id = null;
    super.dispose();
  }

  Future<void> _markRead() async {
    if (_marking) return;
    _marking = true;
    try {
      await ref.read(chatRepoProvider).markRead(widget.conversationId);
      if (mounted) ref.invalidate(conversationsProvider);
    } catch (_) {
      // Not fatal: the chat still works if the SQL function is missing.
    } finally {
      _marking = false;
    }
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    _ctrl.clear();
    await ref.read(chatRepoProvider).send(widget.conversationId, text);
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      }
    });
  }

  Widget _avatarDot(AppPalette c, double r) => CircleAvatar(
        radius: r,
        backgroundColor: c.surfaceAlt,
        backgroundImage: _avatar != null ? NetworkImage(_avatar!) : null,
        child: _avatar == null ? Icon(Icons.person, size: r) : null,
      );

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final uid = ref.read(chatRepoProvider).uid;
    final msgs = ref.watch(messagesProvider(widget.conversationId));

    ref.listen(messagesProvider(widget.conversationId), (_, next) {
      _scrollDown();
      final list = next.valueOrNull ?? const [];
      if (list.any((m) => m['sender_id'] != uid && m['read_at'] == null)) _markRead();
    });

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.pop()),
        centerTitle: false,
        titleSpacing: 0,
        title: Row(children: [
          _avatarDot(c, 16),
          const SizedBox(width: 10),
          Expanded(child: Text(_title, maxLines: 1, overflow: TextOverflow.ellipsis)),
        ]),
      ),
      body: Column(children: [
        Expanded(
          child: msgs.when(
            loading: () => const Center(child: CircularProgressIndicator(color: AppColors.orange)),
            error: (e, _) => Center(child: Text('$e')),
            data: (list) {
              if (list.isEmpty) {
                return Center(child: Text('Зурвас бичиж яриагаа эхлүүлээрэй 👋', style: TextStyle(color: c.textSecondary, fontSize: 13)));
              }
              // "Seen" marker goes under my last message the other person has read.
              int seenIdx = -1, lastMineIdx = -1;
              for (var i = 0; i < list.length; i++) {
                if (list[i]['sender_id'] == uid) {
                  lastMineIdx = i;
                  if (list[i]['read_at'] != null) seenIdx = i;
                }
              }

              return ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final m = list[i];
                  final mine = m['sender_id'] == uid;
                  final next = i + 1 < list.length ? list[i + 1] : null;
                  final lastInGroup = next == null || next['sender_id'] != m['sender_id'];
                  final created = DateTime.tryParse('${m['created_at']}')?.toLocal();
                  final maxW = MediaQuery.of(context).size.width * 0.68;

                  final bubble = Container(
                    constraints: BoxConstraints(maxWidth: maxW),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: mine ? AppColors.orange : c.surfaceAlt,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(18),
                        topRight: const Radius.circular(18),
                        bottomLeft: Radius.circular(mine || !lastInGroup ? 18 : 4),
                        bottomRight: Radius.circular(!mine || !lastInGroup ? 18 : 4),
                      ),
                    ),
                    child: Text(m['body'] ?? '', style: TextStyle(color: mine ? Colors.white : c.textPrimary, fontSize: 14, height: 1.3)),
                  );

                  Widget? footer;
                  if (mine && i == seenIdx) {
                    footer = Padding(
                      padding: const EdgeInsets.only(top: 3, right: 2),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text('Харсан', style: TextStyle(color: c.textSecondary, fontSize: 10)),
                        const SizedBox(width: 4),
                        _avatarDot(c, 7),
                      ]),
                    );
                  } else if (mine && i == lastMineIdx) {
                    footer = Padding(
                      padding: const EdgeInsets.only(top: 3, right: 2),
                      child: Text('Илгээсэн', style: TextStyle(color: c.textSecondary, fontSize: 10)),
                    );
                  }

                  return Padding(
                    padding: EdgeInsets.only(bottom: lastInGroup ? 10 : 2),
                    child: mine
                        ? Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                            bubble,
                            if (lastInGroup && created != null && footer == null)
                              Padding(padding: const EdgeInsets.only(top: 3, right: 2), child: Text(DateFormat('HH:mm').format(created), style: TextStyle(color: c.textSecondary, fontSize: 10))),
                            if (footer != null) footer,
                          ])
                        : Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                            // Their picture beside the last bubble of each group, like Messenger.
                            SizedBox(width: 32, child: lastInGroup ? _avatarDot(c, 13) : null),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                bubble,
                                if (lastInGroup && created != null)
                                  Padding(padding: const EdgeInsets.only(top: 3, left: 2), child: Text(DateFormat('HH:mm').format(created), style: TextStyle(color: c.textSecondary, fontSize: 10))),
                              ]),
                            ),
                          ]),
                  );
                },
              );
            },
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    hintText: 'Зурвас бичих...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: c.border)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: c.border)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: AppColors.orange)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _send,
                child: Container(
                  width: 44, height: 44,
                  decoration: const BoxDecoration(color: AppColors.orange, shape: BoxShape.circle),
                  child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
