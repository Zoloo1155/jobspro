import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/buttons.dart';
import '../core/widgets/inputs.dart';
import '../repositories/jobs_repository.dart';

/// Star rating + comment for a matched partner. Returns true when saved.
Future<bool> showReviewDialog(
  BuildContext context,
  JobsRepository repo, {
  required String jobId,
  required String revieweeId,
  required String name,
}) async {
  int rating = 5;
  final comment = TextEditingController();
  bool saving = false;

  final saved = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        backgroundColor: ctx.c.surface,
        title: Text('$name-д үнэлгээ өгөх'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 1; i <= 5; i++)
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                onPressed: () => setD(() => rating = i),
                icon: Icon(i <= rating ? Icons.star_rounded : Icons.star_border_rounded, color: AppColors.amber, size: 32),
              ),
          ]),
          const SizedBox(height: 8),
          TextField(controller: comment, maxLines: 4, decoration: const InputDecoration(hintText: 'Сэтгэгдлээ бичнэ үү...')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Цуцлах')),
          SizedBox(
            width: 120,
            child: GradientButton(
              label: 'Илгээх',
              height: 40,
              loading: saving,
              onPressed: () async {
                setD(() => saving = true);
                try {
                  await repo.addReview(jobId: jobId, revieweeId: revieweeId, rating: rating, comment: comment.text.trim());
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on PostgrestException catch (e) {
                  setD(() => saving = false);
                  final dup = e.code == '23505';
                  if (ctx.mounted) showSnack(ctx, dup ? 'Та энэ хүнийг энэ ажлын хувьд аль хэдийн үнэлсэн байна' : e.message, error: true);
                } catch (e) {
                  setD(() => saving = false);
                  if (ctx.mounted) showSnack(ctx, '$e', error: true);
                }
              },
            ),
          ),
        ],
      ),
    ),
  );

  if (saved == true && context.mounted) showSnack(context, 'Сэтгэгдэл хадгалагдлаа');
  return saved == true;
}
