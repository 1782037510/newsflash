import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/news.dart';
import '../state/news_store.dart';
import '../widgets/empty_view.dart';
import '../widgets/news_card.dart';
import 'news_detail_page.dart';

/// 首页：频道筛选 + 新闻列表 + 下拉刷新
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<NewsStore>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('新闻速览'),
        actions: [
          IconButton(
            onPressed: store.loading ? null : store.load,
            tooltip: '刷新',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          _CategoryBar(
            categories: NewsStore.categories,
            selected: store.category,
            onSelected: store.selectCategory,
          ),
          Expanded(child: _buildBody(context, store)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, NewsStore store) {
    if (store.loading && store.news.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (store.error != null && store.news.isEmpty) {
      return EmptyView(
        icon: Icons.cloud_off,
        title: '加载失败',
        description: store.error,
      );
    }

    if (store.news.isEmpty) {
      return const EmptyView(
        icon: Icons.article_outlined,
        title: '该频道暂无内容',
        description: '换个频道或者下拉刷新试试',
      );
    }

    return RefreshIndicator(
      onRefresh: store.load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: store.news.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final news = store.news[index];
          return NewsCard(
            news: news,
            onTap: () => _openDetail(context, news),
          );
        },
      ),
    );
  }

  void _openDetail(BuildContext context, News news) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => NewsDetailPage(news: news)),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final name = categories[index];
          final active = name == selected;
          return Center(
            child: ChoiceChip(
              label: Text(name),
              selected: active,
              showCheckmark: false,
              labelStyle: theme.textTheme.labelLarge?.copyWith(
                color: active
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurfaceVariant,
              ),
              selectedColor: theme.colorScheme.primary,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              side: BorderSide.none,
              onSelected: (_) => onSelected(name),
            ),
          );
        },
      ),
    );
  }
}
