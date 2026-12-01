import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/news_store.dart';

/// 我的：外观设置、本地数据管理、关于
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<NewsStore>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('我的')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Icon(
                      Icons.person_outline,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('本地用户', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          '收藏 ${store.favorites.length} 条 · 数据保存在本机',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('外观', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                _ThemeTile(
                  label: '跟随系统',
                  mode: ThemeMode.system,
                  current: store.themeMode,
                  onSelect: store.setThemeMode,
                ),
                const Divider(height: 1),
                _ThemeTile(
                  label: '浅色',
                  mode: ThemeMode.light,
                  current: store.themeMode,
                  onSelect: store.setThemeMode,
                ),
                const Divider(height: 1),
                _ThemeTile(
                  label: '深色',
                  mode: ThemeMode.dark,
                  current: store.themeMode,
                  onSelect: store.setThemeMode,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('数据', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.history),
                  title: const Text('清空搜索历史'),
                  subtitle: Text('当前 ${store.searchHistory.length} 条'),
                  onTap: store.clearSearchHistory,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.bookmark_remove_outlined),
                  title: const Text('清空收藏'),
                  subtitle: Text('当前 ${store.favorites.length} 条'),
                  onTap: store.clearFavorites,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('关于', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Card(
            child: const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('新闻速览'),
              subtitle: Text('版本 1.0.0 · Flutter 移动应用开发课程作业'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.label,
    required this.mode,
    required this.current,
    required this.onSelect,
  });

  final String label;
  final ThemeMode mode;
  final ThemeMode current;
  final ValueChanged<ThemeMode> onSelect;

  @override
  Widget build(BuildContext context) {
    final selected = mode == current;
    return ListTile(
      title: Text(label),
      trailing: selected
          ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
          : null,
      onTap: () => onSelect(mode),
    );
  }
}
