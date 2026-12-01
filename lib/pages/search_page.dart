import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/news.dart';
import '../state/news_store.dart';
import '../widgets/empty_view.dart';
import '../widgets/news_card.dart';
import 'news_detail_page.dart';

/// 搜索页：输入关键字检索本地新闻，并记录最近搜索
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();

  List<News> _results = const <News>[];
  bool _searched = false;
  bool _loading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search(String keyword) async {
    final query = keyword.trim();
    if (query.isEmpty) {
      return;
    }

    setState(() {
      _loading = true;
      _searched = true;
    });

    final store = context.read<NewsStore>();
    final results = await store.repository.search(query);
    await store.addSearchTerm(query);

    if (!mounted) {
      return;
    }
    setState(() {
      _results = results;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<NewsStore>();

    return Scaffold(
      appBar: AppBar(title: const Text('搜索')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SearchBar(
              controller: _controller,
              hintText: '搜索标题、摘要或频道',
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll<double>(0),
              onSubmitted: _search,
              trailing: [
                IconButton(
                  onPressed: () {
                    _controller.clear();
                    setState(() {
                      _results = const <News>[];
                      _searched = false;
                    });
                  },
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          if (store.searchHistory.isNotEmpty && !_searched)
            _HistorySection(
              history: store.searchHistory,
              onTap: (term) {
                _controller.text = term;
                _search(term);
              },
              onClear: store.clearSearchHistory,
            ),
          Expanded(child: _buildResults(context, store)),
        ],
      ),
    );
  }

  Widget _buildResults(BuildContext context, NewsStore store) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!_searched) {
      return const EmptyView(
        icon: Icons.search,
        title: '输入关键字开始搜索',
        description: '示例：科技、体育、城市',
      );
    }

    if (_results.isEmpty) {
      final sample = store.searchHistory.isNotEmpty
          ? store.searchHistory.first
          : '科技';
      return EmptyView(
        icon: Icons.search_off,
        title: '没有找到相关内容',
        description: '换个关键字试试，比如“$sample”',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: _results.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final news = _results[index];
        return NewsCard(
          news: news,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => NewsDetailPage(news: news)),
          ),
        );
      },
    );
  }
}

class _HistorySection extends StatelessWidget {
  const _HistorySection({
    required this.history,
    required this.onTap,
    required this.onClear,
  });

  final List<String> history;
  final ValueChanged<String> onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('最近搜索', style: theme.textTheme.labelLarge),
              TextButton(onPressed: onClear, child: const Text('清空')),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: history
                .map(
                  (term) => ActionChip(
                    label: Text(term),
                    onPressed: () => onTap(term),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
