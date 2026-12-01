import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../models/news.dart';
import '../state/news_store.dart';

/// 详情页：标题、来源信息与正文，右上角可直接收藏
class NewsDetailPage extends StatelessWidget {
  const NewsDetailPage({super.key, required this.news});

  final News news;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = context.watch<NewsStore>();
    final isFavorite = store.isFavorite(news.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('详情'),
        actions: [
          IconButton(
            onPressed: () => store.toggleFavorite(news),
            tooltip: isFavorite ? '取消收藏' : '收藏',
            icon: Icon(isFavorite ? Icons.bookmark : Icons.bookmark_border),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              news.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  news.category,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${news.source} · ${formatRelativeTime(news.publishedAt)}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 16),
            ..._paragraphs(theme),
          ],
        ),
      ),
    );
  }

  List<Widget> _paragraphs(ThemeData theme) {
    final text = news.content.isEmpty ? news.summary : news.content;
    final blocks = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty);

    return blocks
        .map(
          (line) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              line,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.75),
            ),
          ),
        )
        .toList();
  }
}
