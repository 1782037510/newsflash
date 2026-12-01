import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/news_store.dart';
import '../widgets/empty_view.dart';
import '../widgets/news_card.dart';
import 'news_detail_page.dart';

/// 收藏页：展示本地保存的新闻，支持一键清空
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<NewsStore>();

    return Scaffold(
      appBar: AppBar(
        title: Text('我的收藏（${store.favorites.length}）'),
        actions: [
          if (store.favorites.isNotEmpty)
            IconButton(
              tooltip: '清空收藏',
              onPressed: store.clearFavorites,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: store.favorites.isEmpty
          ? const EmptyView(
              icon: Icons.bookmark_border,
              title: '还没有收藏',
              description: '在列表或详情页点击书签图标即可收藏',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: store.favorites.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final news = store.favorites[index];
                return NewsCard(
                  news: news,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => NewsDetailPage(news: news),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
