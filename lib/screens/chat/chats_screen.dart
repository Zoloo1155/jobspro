import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/header_widgets.dart';
import '../../core/widgets/inputs.dart';
import '../../models/conversation.dart';
import '../../repositories/chat_repository.dart';

class ChatsScreen extends ConsumerStatefulWidget {
  const ChatsScreen({super.key});
  @override
  ConsumerState<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends ConsumerState<ChatsScreen> {
  String _tab = 'Бүгд';

  Future<void> _refresh() async {
    await ref.refresh(conversationsProvider.future);
  }

  void _actions(Conversation conv) {
    final repo = ref.read(chatRepoProvider);
    final id = conv.id;
    final favorite = conv.favorite;
    final muted = conv.muted;

    Future<void> run(Future<void> Function() fn) async {
      Navigator.pop(context);
      await fn();
      ref.invalidate(conversationsProvider);
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: context.c.surface,
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.star_border), title: Text(favorite ? 'Дуртайгаас хасах' : 'Дуртайд нэмэх'), onTap: () => run(() => repo.toggleFlag(id, 'favorite_by', !favorite))),
          ListTile(leading: const Icon(Icons.volume_off_outlined), title: Text(muted ? 'Дуугаргах' : 'Дуугүй болгох'), onTap: () => run(() => repo.toggleFlag(id, 'muted_by', !muted))),
          ListTile(leading: const Icon(Icons.archive_outlined), title: const Text('Архивлах'), onTap: () => run(() => repo.toggleFlag(id, 'archived_by', true))),
          ListTile(leading: const Icon(Icons.delete_outline, color: AppColors.red), title: const Text('Чатыг устгах', style: TextStyle(color: AppColors.red)), onTap: () => run(() => repo.deleteConversation(id))),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final convs = ref.watch(conversationsProvider);
    return SafeArea(
      child: Column(children: [
        const TabHeader('Чат'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(children: [
            for (final t in ['Бүгд', 'Уншаагүй', 'Дуртай'])
              Padding(padding: const EdgeInsets.only(right: 8), child: SelectChip(label: t, selected: _tab == t, onTap: () => setState(() => _tab = t))),
          ]),
        ),
        Expanded(
          child: convs.when(
            loading: () => const Center(child: CircularProgressIndicator(color: AppColors.orange)),
            error: (e, _) => StateMessage(icon: Icons.error_outline, title: 'Чатыг ачаалж чадсангүй', subtitle: '$e'),
            data: (list) {
              var items = list.where((x) => !x.archived).toList();
              if (_tab == 'Дуртай') items = items.where((x) => x.favorite).toList();
              if (_tab == 'Уншаагүй') items = items.where((x) => x.unread > 0).toList();
              if (items.isEmpty) {
                return const StateMessage(icon: Icons.chat_bubble_outline, title: 'Одоогоор чат алга 👋', subtitle: 'Хэн нэгэн зурвас бичихэд шинэ чат энд харагдана.');
              }
              return RefreshIndicator(
                onRefresh: _refresh,
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final conv = items[i];
                    final name = conv.otherName;
                    final avatar = conv.otherAvatar;
                    final n = conv.unread;
                    final hasUnread = n > 0;
                    final mine = conv.lastFromMe;
                    final seen = conv.seenByOther;
                    final time = conv.lastMessageAt;
                    final last = conv.lastMessage;
                    final muted = conv.muted;

                    return InkWell(
                      onLongPress: () => _actions(conv),
                      onTap: () async {
                        await context.push('/chat/${conv.id}', extra: ChatArgs(title: name, avatar: avatar, otherId: conv.otherId));
                        ref.invalidate(conversationsProvider);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        child: Row(children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: c.surfaceAlt,
                            backgroundImage: avatar != null ? NetworkImage(avatar) : null,
                            child: avatar == null ? const Icon(Icons.person) : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Flexible(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: hasUnread ? FontWeight.w800 : FontWeight.w600, fontSize: 15))),
                                if (muted) Padding(padding: const EdgeInsets.only(left: 6), child: Icon(Icons.volume_off, size: 13, color: c.textSecondary)),
                              ]),
                              const SizedBox(height: 3),
                              Text(
                                '${mine ? 'Та: ' : ''}$last',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: hasUnread ? c.textPrimary : c.textSecondary,
                                  fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w400,
                                ),
                              ),
                            ]),
                          ),
                          const SizedBox(width: 8),
                          Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                            if (time != null) Text(shortTime(time), style: TextStyle(color: hasUnread ? AppColors.orange : c.textSecondary, fontSize: 10, fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w400)),
                            const SizedBox(height: 6),
                            // Messenger style: unread badge, or the other person's tiny avatar when they have seen your message.
                            if (hasUnread)
                              Container(
                                constraints: const BoxConstraints(minWidth: 20),
                                height: 20,
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(10)),
                                alignment: Alignment.center,
                                child: Text(n > 9 ? '9+' : '$n', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                              )
                            else if (seen)
                              CircleAvatar(
                                radius: 9,
                                backgroundColor: c.surfaceAlt,
                                backgroundImage: avatar != null ? NetworkImage(avatar) : null,
                                child: avatar == null ? const Icon(Icons.person, size: 10) : null,
                              )
                            else if (mine)
                              Icon(Icons.check_circle_outline, size: 16, color: c.textSecondary)
                            else
                              const SizedBox(height: 18),
                          ]),
                        ]),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}
