import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/models/comment.dart';
import '../providers/news_provider.dart';
import 'comment_tile.dart';

class CommentSection extends StatefulWidget {
  const CommentSection({super.key, required this.newsId});

  final String newsId;

  @override
  State<CommentSection> createState() => _CommentSectionState();
}

class _CommentSectionState extends State<CommentSection> {
  final TextEditingController _inputController = TextEditingController();

  List<Comment> _comments = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  int _page = 1;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _load({bool more = false}) async {
    if (more && (!_hasMore || _isLoadingMore)) return;
    setState(() {
      if (more) {
        _isLoadingMore = true;
      } else {
        _isLoading = true;
      }
    });
    try {
      final page = more ? _page + 1 : 1;
      final result = await context
          .read<NewsProvider>()
          .fetchComments(widget.newsId, page: page);
      if (!mounted) return;
      setState(() {
        if (more) {
          _comments = [..._comments, ...result.comments];
        } else {
          _comments = result.comments;
        }
        _page = result.page;
        _hasMore = result.hasMore;
        _total = result.total;
      });
    } catch (_) {
      // Комментарии не критичны — тихо.
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  Future<void> _submit() async {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    final auth = context.read<AuthProvider>();
    final tempId = 'temp-${DateTime.now().microsecondsSinceEpoch}';
    final optimistic = Comment(
      id: tempId,
      content: text,
      authorId: auth.currentUser?.id ?? '',
      authorName: auth.currentUser?.username ?? 'Вы',
      createdAt: DateTime.now(),
    );

    setState(() {
      _comments = [optimistic, ..._comments];
      _total += 1;
    });
    _inputController.clear();
    FocusScope.of(context).unfocus();

    try {
      final real =
          await context.read<NewsProvider>().addComment(widget.newsId, text);
      if (!mounted) return;
      setState(() {
        final i = _comments.indexWhere((c) => c.id == tempId);
        if (i != -1) _comments[i] = real;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _comments.removeWhere((c) => c.id == tempId);
        _total = (_total - 1).clamp(0, 1 << 30);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is AppException ? e.message : 'Не удалось отправить комментарий',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Комментарии ($_total)', style: AppTextStyles.headingSmall),
        const SizedBox(height: 12),
        if (_isLoading) ...[
          const LoadingShimmer(height: 60),
          const SizedBox(height: 8),
          const LoadingShimmer(height: 60),
        ] else if (_comments.isEmpty) ...[
          Text(
            'Пока нет комментариев',
            style: AppTextStyles.bodySmall,
          ),
        ] else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _comments.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, color: AppColors.border),
            itemBuilder: (_, i) => CommentTile(comment: _comments[i]),
          ),
        if (_hasMore)
          TextButton(
            onPressed: _isLoadingMore ? null : () => _load(more: true),
            child: const Text('Загрузить ещё'),
          ),
        const SizedBox(height: 16),
        if (isLoggedIn)
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _inputController,
                  minLines: 1,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Написать комментарий...',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.send, color: AppColors.primary),
                onPressed: _submit,
              ),
            ],
          )
        else
          Center(
            child: Text(
              'Войдите, чтобы оставить комментарий',
              style: AppTextStyles.bodySmall,
            ),
          ),
      ],
    );
  }
}
